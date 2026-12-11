# Copyright (c) 2026 grwtsk contributors. Released under MIT license.
"""Exact checks for the ordered CircuitSource semantics and its constant-one adapter."""
import json
from collections import Counter
from itertools import product
from random import Random

# A coefficient vector represents sum c_i omega^i, 0 <= i < 4.
ZERO = (0, 0, 0, 0)
ONE = (1, 0, 0, 0)


def rot(c, k):
    for _ in range(k % 8):
        c = (-c[3], c[0], c[1], c[2])
    return c


def add(x, y):
    return tuple(a + b for a, b in zip(x, y))


def parts(c):
    u, v, w, x = c
    return sum(a*a for a in c), u*v + v*w + w*x - u*x


def tally(vals):
    rational = radical = 0
    for vector in vals:
        a, b = parts(vector)
        rational += a
        radical += b
    return rational, radical


def bit(x, i):
    return (x >> i) & 1


def placed(x, i, b):
    return (x & ~(1 << i)) | (b << i)


def compile_word(gs, mask):
    result = []
    i = 0
    for g in gs:
        result.append(g)
        if g[0] == 'T':
            if bit(mask, i):
                result.extend([g]*4)
            i += 1
    return result


def paths(gs, inp):
    result = [(inp, 0, 0)]
    i = 0
    for name, a, *target in gs:
        nxt = []
        for x, phase, sig in result:
            b = bit(x, a)
            if name == 'H':
                nxt.append((placed(x, a, 0), phase, sig))
                nxt.append((placed(x, a, 1), (phase + 4*b) % 8, sig))
                continue
            if name in ('X', 'Y'):
                x ^= 1 << a
                if name == 'Y':
                    phase += 2 + 4*b
            elif name in ('Z', 'S', 'Sdg', 'T', 'Tdg'):
                phase += {'Z':4, 'S':2, 'Sdg':6, 'T':1, 'Tdg':7}[name]*b
                if name == 'T':
                    sig |= b << i
            else:
                v = target[0]
                d = bit(x, v)
                if name == 'CX':
                    x ^= b << v
                elif name == 'CZ':
                    phase += 4*b*d
                elif name == 'SWAP':
                    x = placed(placed(x, a, d), v, b)
                else:
                    raise ValueError(name)
            nxt.append((x, phase % 8, sig))
        i += name == 'T'
        result = nxt
    return result


def lower(gs, anc):
    out = []
    def t(w, k):
        return [('T', w)] * k

    for name, a, *target in gs:
        if name in ('H', 'T', 'CX'):
            block = [(name, a, *target)]
        elif name in ('Z','S','Sdg','Tdg'):
            block = t(a, {'Z':4, 'S':2, 'Sdg':6, 'Tdg':7}[name])
        elif name in ('X','Y'):
            block = (t(anc,2)+t(a,4) if name=='Y' else [])+[('CX',anc,a)]
        else:
            v = target[0]
            c = [('CX',a,v)]
            if name == 'CZ':
                block = t(a,2)+t(v,2)+c+t(v,6)+c
            elif name == 'SWAP':
                block = c+[('CX',v,a)]+c
            else:
                raise ValueError(name)
        out.extend(block)
    return out


def propagate(gs, q, inp):
    """Independent dense numerator update by output index, as in #1881."""
    z = [ZERO]*(1<<q)
    z[inp] = ONE
    for name, w, *rest in gs:
        if name == 'H':
            z = [add(z[x^(1<<w)], rot(z[x],4)) if bit(x,w) else
                 add(z[x],z[x^(1<<w)]) for x in range(len(z))]
        elif name == 'T':
            z = [rot(c,1) if bit(x,w) else c for x,c in enumerate(z)]
        else:
            assert name == 'CX'
            z = [z[x^(bit(x,w)<<rest[0])] for x in range(len(z))]
    return z


def check(q, gs, inp, count):
    base = paths(gs,inp)
    h = sum(g[0]=='H' for g in gs)
    n = sum(g[0]=='T' for g in gs)
    assert len(base)==1<<h
    # Independent ordered-pair channels, integer coordinates, for acceptance at wire 0 = 0.
    channels = [ZERO]*(1<<n)
    for x,j,s in base:
        for y,k,u in base:
            if x==y and bit(x,0)==0:
                channels[s^u] = add(channels[s^u],rot(ONE,j-k))
    examples = []
    for mask in range(1<<n):
        word = compile_word(gs,mask)
        new = paths(word,inp)
        assert len(word)==len(gs)+4*mask.bit_count()
        assert sum(g[0]=='H' for g in word)==h
        v = [ZERO]*(1<<q)
        for (x,j,s),(y,k,_) in zip(base,new,strict=True):
            assert y==x and k==(j+4*(mask&s).bit_count())%8
            v[x] = add(v[x], rot(ONE,k))
        native = lower(word,q)
        assert sum(g[0]=='H' for g in native)==h
        z = propagate(native,q+1,inp+(1<<q))
        assert z==[ZERO]*(1<<q)+v
        assert tally(v)==(1<<h,0)
        a,b = tally(v[::2])
        # The real number a+b sqrt(2) has coordinates [a,b,0,-b].
        walsh = ZERO
        for e,c in enumerate(channels):
            walsh = add(walsh,rot(c,4*((mask&e).bit_count()%2)))
        assert walsh==(a,b,0,-b)
        examples.append([a,b,1<<h])
        count['masks']+=1
        count['indexed_paths']+=len(base)
    count['circuit_inputs']+=1
    return examples


def ccx(a, b, c):
    return [('H',c),('CX',b,c),('Tdg',c),('CX',a,c),('T',c),('CX',b,c),
            ('Tdg',c),('CX',a,c),('T',b),('T',c),('H',c),('CX',a,b),
            ('T',a),('Tdg',b),('CX',a,b)]


def dense_family():
    # Verify the reversible AND primitive with its phase, on every basis column.
    block = ccx(0,1,2)
    for x in range(8):
        z = propagate(lower(block,3),4,x+8)
        target = (x ^ ((bit(x,0) & bit(x,1)) << 2)) + 8
        assert z == [(2,0,0,0) if y==target else ZERO for y in range(16)]
    result = []
    for n in range(1,5):
        q = 2*n-1
        word = []
        for w in range(n):
            word += [('H',w),('T',w),('Tdg',w),('H',w),('X',w)]
        last=0
        for w in range(1,n):
            word.extend(ccx(last,w,n+w-1))
            last=n+w-1
        h=sum(g[0]=='H' for g in word)
        spectrum = []
        for m in range(1<<n):
            # Coordinates after the n gadget occurrences have mask bit zero.
            z=propagate(lower(compile_word(word,m),q),q+1,1<<q)
            num=tally(c for x,c in enumerate(z) if bit(x,last))
            assert num==(int(m==0)*(1<<h),0)
            spectrum.append(num[0]//(1<<h))
        numerators=[sum((-1 if (m&e).bit_count()%2 else 1)*v
                        for m,v in enumerate(spectrum)) for e in range(1<<n)]
        assert numerators==[1]*(1<<n)
        result.append({'n':n,'nonzero_channels':len(numerators),
                       'each_weight':[1,1<<n]})
    return result


def main():
    count=Counter()
    names=['H','X','Y','Z','S','Sdg','T','Tdg']
    one=[(g,0) for g in names]
    for length in range(4):
        for gs in product(one,repeat=length):
            for inp in range(2):
                check(1,gs,inp,count)
    two=[(g,w) for g in names for w in (0,1)]
    two += [(g,w,1-w) for g in ('CX','CZ','SWAP') for w in (0,1)]
    for gs in product(two,repeat=2):
        for inp in range(4):
            check(2,gs,inp,count)
    rng=Random(1881)
    for _ in range(80):
        gs=[rng.choice(two) for _ in range(9)]
        for inp in range(4):
            check(2,gs,inp,count)
    hth=[('H',0),('T',0),('H',0)]
    pair=check(1,hth,0,count)
    assert pair==[[2,1,4],[2,-1,4]]
    mixed=[('H',0),('CX',0,1),('T',1),('SWAP',1,0),('T',0),('Tdg',0),
           ('Y',1),('CZ',1,0),('H',0),('H',1)]
    for inp in range(4):
        check(2,mixed,inp,count)
    # A label on the negative HH path aligns both endpoint sums, doubling the mass.
    hh=paths([('H',0),('H',0)],0)
    mag=[ZERO,ZERO]
    for x,j,_ in hh:
        mag[x]=add(mag[x],rot(ONE,j+4*(j==4)))
    assert tally(mag)==(8,0)
    print(json.dumps({'checks':dict(count),'HTH_zero_output_a_b_D':pair,
        'HTH_endpoint_phase_signature':paths(hth,0),
        'HT5H_endpoint_phase':[(x,j) for x,j,_ in paths(compile_word(hth,1),0)],
        'arbitrary_HH_label_total_mass':[8,0,4],
        'dense_family':dense_family()},indent=2))
if __name__=='__main__':
    main()
