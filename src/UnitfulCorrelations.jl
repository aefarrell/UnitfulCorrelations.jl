module UnitfulCorrelations

using Unitful: Quantity, ustrip, @u_str

export @ucorrel

"""
    _ucorrel_wrapper(fname, argsyms, argunits, funit)

Takes a function name `fname`, list of arguments as symbols `argsyms`, a list of unit
strings for the arguments `argunits`, and a unit string for the function output `funit`
and returns the escaped expression for the function wrapper.

This is used by the macros below
"""
function _ucorrel_wrapper(fname, argsyms, argunits, funit)
    @assert length(argunits) == length(argsyms) (
            "Got $(length(argunits)) units for $(length(argsyms)) arguments")

    wrapper_args = [Expr(:(::), a, :Quantity) for a in argsyms]
    strip_units = [Expr(:(=), a, Expr(:call, :ustrip, u, a))
                   for (u, a) in zip(argunits, argsyms)]
    quote
        function $(esc(fname))($(esc.(wrapper_args)...))::Quantity
            $(esc(Expr(:block, strip_units...)))
            res = $(esc(fname))($(esc.(argsyms)...))
            return res * $(esc(funit))
        end
    end
end

# if only one argument and one unit string, put it in a tuple
_unit_tuple(argunits::Expr) = argunits.head == :tuple ? argunits.args : (argunits,)

macro ucorrel(f::Symbol, in_units::Expr, out_unit::Expr)
    argunits = _unit_tuple(in_units)
    argsyms = [gensym(:x) for _ in argunits] # don't know the arguments
    _ucorrel_wrapper(f, argsyms, argunits, out_unit)
end

macro ucorrel(fblock::Expr, in_units::Expr, out_unit::Expr)
    @assert fblock.head == :function "Must be a function block"
    fname = fblock.args[1].args[1]
    argsyms = fblock.args[1].args[2:end]
    argunits = _unit_tuple(in_units)
    wrapped_function = _ucorrel_wrapper(fname, argsyms, argunits, out_unit)
    quote
        $(esc(fblock))
        $wrapped_function
    end
end

end
