"""Assemble signed physical blocks in the cell basis 1, 2s/h-1."""
from fractions import Fraction as F
from dyadic import I, BITS, integer as num, rat, exp, log
from geometry import partition, prime_translations

ZERO=num(0)
ONE=num(1)


def moment(a,h):
    e=exp(-a*h)
    m0=(1-e)/a
    m1=2*(1-(1+a*h)*e)/(h*a**2)-m0
    return m0,m1


def physical_matrices(gs,width,pi,contact,pnorm,pole_min,mu,beta):
    E=partition(F(7,2))
    loge=[log(rat(x.numerator,x.denominator)) if x!=1 else ZERO for x in E]
    # Equal halves of every cell are transported to equal halves of its mate.
    cuts=[x for l,r in zip(loge,loge[1:]) for x in (l,(l+r)/2)]+[loge[-1]]
    h=[r-l for l,r in zip(cuts,cuts[1:])]
    cells=len(h)
    dim=2*cells
    def blank():
        return [[ZERO]*(i+1) for i in range(dim)]
    mass=blank()
    for i,length in enumerate(h):
        mass[2*i][2*i]=length
        mass[2*i+1][2*i+1]=length/3
    primes=[]
    for p in (2,3):
        mat=blank()
        w=log(num(p))/num(p).sqrt()
        for l,r in prime_translations(E,p):
            for off in (0,1):
                i=2*(l-1)+off
                j=2*(r-1)+off
                for deg in (0,1):
                    mat[2*j+deg][2*i+deg]=w*mass[2*i+deg][2*i+deg]
        primes.append(mat)
    plus=[]
    minus=[]
    for i,length in enumerate(h):
        m=moment(rat(1,2),length)
        for deg in (0,1):
            plus.append(exp(cuts[i+1]/2)*((-1)**deg)*m[deg])
            minus.append(exp(-cuts[i]/2)*m[deg])
    pole=[[plus[i]*minus[j]+minus[i]*plus[j] for j in range(i+1)] for i in range(dim)]
    filters=blank()
    for gr in gs:
        a,g=gr.a,gr.g
        m=[moment(a,length) for length in h]
        for i,length in enumerate(h):
            filters[2*i][2*i]+=g*(2*length/a-2*m[i][0]/a)
            filters[2*i+1][2*i+1]+=g*(2*length/(3*a)+2*(1/a+2/(a*a*length))*m[i][1])
            for j in range(i):
                gap=ZERO if i==j+1 else cuts[i]-cuts[j+1]
                coeff=g*exp(-a*gap)
                for di in (0,1):
                    for dj in (0,1):
                        filters[2*i+di][2*j+dj]+=coeff*m[i][di]*((-1)**dj)*m[j][dj]
    alpha=sum((gr.w for gr in gs),ZERO)-contact
    K=[[alpha*mass[i][j]-primes[0][i][j]-primes[1][i][j]
        +pole[i][j]-filters[i][j] for j in range(i+1)] for i in range(dim)]
    hmax=I(max(x.lo for x in h),max(x.hi for x in h))
    d=beta(gs,(pi/hmax)**2)+pole_min-pnorm-mu
    if d.lo<=0:
        raise ArithmeticError("affine complementary bound")
    # Source interpolation bound, with exact original squared-rate budget.
    budget=sum((gr.w*gr.a2 for gr in gs),ZERO)
    b=hmax**2/pi**2*(budget+(2*width-pole_min)/4)
    def contract_constant(A):
        return sum((A[i][j]*(1 if i==j else 2)
                    for i in range(0,dim,2) for j in range(0,i+1,2)),ZERO)
    pole_const=8*(exp(width/2)-1)*(1-exp(-width/2))
    prime_const=[2*log(num(p))/num(p).sqrt()*(width-log(num(p))) for p in (2,3)]
    constant=-contact*width+pole_const-sum(prime_const,ZERO)
    constant+=sum((2*gr.g*(1-exp(-gr.a*width))/gr.a2 for gr in gs),ZERO)
    for mat,expected in zip((mass,*primes,pole,K),(width,*prime_const,pole_const,constant)):
        observed=contract_constant(mat)
        if expected.lo>observed.hi or observed.lo>expected.hi:
            raise ArithmeticError("constant-mode physical block check")
    # Evaluate the published one-sided scalar gate on a further aligned
    # refinement. Its retained estimate follows from the spectral floor.
    refined=(1<<24)
    b_ref=b/(refined//2)**2
    mu_ref=mu/2
    d_ref=alpha-pnorm-b_ref-mu_ref
    correction=mu_ref+b_ref**2/d_ref
    if d_ref.lo<=0 or correction.hi>=mu.lo:
        raise ArithmeticError("aligned mesh corollary")
    def pairs(mat):
        return [[x.pair() for x in row] for row in mat]
    return {"fraction_bits":BITS,"basis":"cell order, then 1 and 2s/h-1; lower triangles",
            "coarse_cuts_exp":list(map(str,E)),"equal_subcells_each":2,"coordinate_count":dim,
            "original_rate_count":1<<19,"group_count":len(gs),"alpha":alpha.pair(),
            "max_cell_width":hmax.pair(),"prime_norm":pnorm.pair(),
            "affine_complement_after_margin":d.pair(),"derivative_mixed_upper":b.pair(),
            "fine_mesh_corollary":{"subcells_each":refined,"physical_coordinates":14*refined,
                                "b":b_ref.pair(),"d":d_ref.pair(),"retained_charge":correction.pair(),
                                "floor":"1/20000000000"},
            "matrices":dict(zip(("mass","prime_2","prime_3","signed_pole","sum_group_kernels","retained"),
                                map(pairs,(mass,*primes,pole,filters,K))))}
