# A density promise at an oracle where total P equals BQP

By grwtsk contributors

Let $T=\mathrm{TQBF}$, let $G$ be Cohen generic relative to $T$, and take the ordinary Boolean oracle $O=T\oplus G$. Then

$$
\mathrm P^O=\mathrm{BPP}^O=\mathrm{BQP}^O=\mathrm{AWPP}^O,
\qquad
\mathrm{PromiseBPP}^O\not\subseteq\mathrm{PromiseP}^O .
$$

The witness for the second assertion asks about the fraction of all length-$n$ strings that belong to $G$. The same diagonalization gives a one-sided-error subpromise and a two-block variant with zero error on promised inputs.

## Which generic oracle gives the collapse?

The join answers $0z$ by $T(z)$ and $1z$ by $G(z)$. A Cohen condition is a finite partial assignment of bits to strings in the $G$ component. A set of conditions is dense when every condition has an extension in it. Genericity relative to $T$ means that $G$ extends a condition in every dense set arithmetically definable with predicate $T$. Such generics exist by successively meeting the countably many requirements. Finite conditions may specify every bit in an exponentially large block. [Miloschewsky, Podder and Rudolph, Definitions 2.16–2.17 and Lemma 2.18](https://arxiv.org/pdf/2609.07945#page=7)

Fenner, Fortnow, Kurtz and Li prove in Theorem 6.18(2) that the hypothesis $\mathrm P=\mathrm{PSPACE}$ gives $\mathrm P^G=\mathrm{AWPP}^G$ for Cohen generics. The paragraph following that theorem explicitly relativizes the argument to a fixed PSPACE-complete base. Here $\mathrm P^T=\mathrm{PSPACE}^T=\mathrm{PSPACE}$ because a polynomial-space computation can simulate its TQBF queries in polynomial space. Rerelativizing gives $\mathrm P^{T\oplus G}=\mathrm{AWPP}^{T\oplus G}$. The relativizing inclusion $\mathrm{BQP}\subseteq\mathrm{AWPP}$ supplies the stated equality of total language classes. Fortnow and Rogers use unrestricted finite conditions for Theorem 3.6 and Corollary 3.7. Their later UP-intersection construction uses a different forcing notion with restrictions on populated lengths. The full-block argument below uses the unrestricted Cohen conditions. [Fenner et al., Theorem 6.18 and following paragraph](https://lance.fortnow.com/papers/files/obt.pdf#page=33) · [Fortnow and Rogers, §2.6, Theorems 3.1 and 3.6, Corollary 3.7](https://arxiv.org/pdf/cs/9811023#page=7) · [Explicit relative-base statement, Theorem 2.19](https://arxiv.org/pdf/2609.07945#page=8)

## The full-block density problem

For input $1^n$ with $n\ge1$, write $d_G(n)=2^{-n}|G\cap\{0,1\}^n|$. The yes side has $d_G(n)\ge2/3$ and the no side has $d_G(n)\le1/3$. Other inputs are outside the promise. Sampling a uniform $z\in\{0,1\}^n$ and returning $O(1z)$ meets both error bounds with one oracle query.

Fix a deterministic oracle machine $D$ with polynomial clock $q$. Define $\mathcal D_D$ to consist of finite conditions $\sigma$ for which there is an $n$ satisfying all of the following.

1. The condition assigns every string in $\{0,1\}^n$.
2. The computation $D^{T\oplus\sigma}(1^n)$ finishes with every query to the $G$ component in the domain of $\sigma$.
3. Either $D$ accepts and the entire block is zero, or $D$ rejects and the block has density at least $2/3$.

These conditions persist under extension because the entire block and all answers along the computation are fixed. Membership in $\mathcal D_D$ is arithmetically definable relative to $T$. For a given finite $\sigma$ and candidate $n$, one can inspect the block and simulate the clocked machine, using the fixed $T$ whenever it makes a base query.

To prove density, start from any finite $\tau$. Choose $n$ larger than every length in its domain, with $q(n)<2^n/3$. Simulate $D$ using $T$ and $\tau$, replying zero to each fresh $G$ query and recording it, even if its length differs from $n$. If $D$ accepts, assign zero to the remainder of the $n$-block. If $D$ rejects, assign one to every as-yet-unassigned string in the block. At most $q(n)$ block entries were queried, so the latter block has density greater than $2/3$. The chosen completion preserves the recorded transcript and belongs to $\mathcal D_D$.

Genericity meets $\mathcal D_D$ for every clocked $D$. Each such machine gives a wrong answer on a promised input, so the density problem has no total $\mathrm P^O$ separator. The proof already gives this conclusion when the no side is restricted to completely empty blocks. The sampler has one-sided error under that restriction. Since the input is unary, one advice bit per length would suffice. The separation is uniform.

## A zero-error variant

Use the two blocks $G(0z),G(1z)$ with $|z|=n$. Promise that one block is empty and the other has density at least $2/3$. Return the tag of the dense block. Query both tags at uniformly chosen $z$. On promised inputs, observing a one certifies the answer, and an inconclusive trial has probability at most $1/3$. Thus a single trial always halts with either a certified bit or an inconclusive symbol. Independent retries have expected cost at most $3/2$ trials on the promise.

For each deterministic $D$, keep its fresh answers at zero and choose $n+1$ larger than every initially assigned length, again requiring $q(n)<2^n/3$. After observing its output $b$, complete block $b$ with zeros and block $1-b$ with ones wherever an answer has not been fixed. This is a finite condition that fixes both blocks and forces an incorrect answer. The same definability and density argument applies to the very same generic $G$.

Kabanets, Rackoff and Cook previously constructed an oracle separating deterministic from randomized real-valued approximation while total P and BPP coincide. Miloschewsky, Podder and Rudolph prove a different promise separation against polynomial advice using Simon instances at a Cohen-generic extension. The conclusions here concern total language classes and uniform promise classes at $T\oplus G$. [Kabanets, Rackoff and Cook, *Efficiently approximable real-valued functions*](https://www.cs.sfu.ca/~kabanets/Research/app.html) · [Miloschewsky, Podder and Rudolph, Theorem 4.6](https://arxiv.org/pdf/2609.07945#page=15)
