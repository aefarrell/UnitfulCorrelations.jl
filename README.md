# UnitfulCorrelations
[![LICENSE](https://img.shields.io/badge/license-MIT-lightgrey.svg)](https://github.com/aefarrell/UnitfulCorrelations.jl/blob/main/LICENSE)
[![Build Status](https://github.com/aefarrell/UnitfulCorrelations.jl/workflows/CI/badge.svg)](https://github.com/aefarrell/UnitfulCorrelations.jl/actions)
[![Coverage](https://codecov.io/gh/aefarrell/UnitfulCorrelations.jl/branch/main/graph/badge.svg)](https://codecov.io/gh/aefarrell/UnitfulCorrelations.jl)


A simple macro for working with empirical correlations and `Unitful`.

## Installation

UnitfulCorrelations.jl can be installed using Julia's built-in package manager. 
In a Julia session, enter the package manager mode by hitting `]`, then run the
command

```julia
pkg> add https://github.com/aefarrell/UnitfulCorrelations.jl
```


## Examples
Suppose you have an empirical correlation $f(x) = 0.92 x^{0.2}$, where it is 
given that $x$ is in meters and $f$ is in seconds. You could figure out the 
units that the constants must have to make everything work out, or write a
function that uses `ustrip()` to manage units, but that can get tedious if there
are a lot of these. 

The macro `@ucorrel` does this for you, adding another method for the case
where the function is called with units. The arguments are: function (or 
function block), input units, output units.

```julia

f(x) = 0.92*x^0.2
@ucorrel f u"m" u"s"

# f(2) == 1.0568024865972723
# f(2 u"m") == 1.0568024865972723 u"s"
```

this can also be done with a function block

```julia

@ucorrel function f(x)
    return 0.92*x^0.2
end u"m" u"s"

# f(2) == 1.0568024865972723
# f(2 u"m") == 1.0568024865972723 u"s"
```

If the correlation has more than one input, provide a tuple of units in order for the arguments to the function.

```julia
g(x,y) = 0.92*(x^0.2)*(y^0.3)

@ucorrel g (u"m", u"kg") u"s"

# g(2,3) == 1.4693667325277713
# g(2 u"m", 3 u"kg") == 1.4693667325277713 u"s"
