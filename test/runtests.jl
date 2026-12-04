using Unitful
using UnitfulCorrelations
using Test

@testset "UnitfulCorrelations.jl" begin
    
    foo(x) = x^2
    @ucorrel foo u"m" u"s"
    @test foo(2) == 4
    @test foo(2u"m") == 4u"s"

    @ucorrel function bar(x)
        x^3
    end u"m" u"K"
    @test bar(2) == 8
    @test bar(2u"m") == 8u"K"

    baz(x,y) = x^2 + y^2
    @ucorrel baz (u"m", u"kg") u"s"
    @test baz(2,3) == 13
    @test baz(2u"m", 3u"kg") == 13u"s"

    @ucorrel function bla(x,y)
        x^3 + y^3
    end (u"m", u"kg") u"s"
    @test bla(2,3) == 35
    @test bla(2u"m", 3u"kg") == 35u"s"

end
