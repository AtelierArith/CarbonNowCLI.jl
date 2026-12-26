using CarbonNowCLI: generate_carbon_url, run_cli
using URIs: URI, queryparams
using Test

@testset "Carbon URLs" begin
    text = "# 日本語\nπ = 3 & 1 + 2"
    url = generate_carbon_url(code = text, font_family = "Fira Code", theme = "a&b")
    params = queryparams(URI(url))
    @test params["code"] == text
    @test params["fm"] == "Fira Code"
    @test params["t"] == "a&b"
end

@testset "Command exit status" begin
    mktempdir() do dir
        path = joinpath(dir, "file with spaces.MD")
        write(path, "# Hello")
        urls = String[]
        @test run_cli([path], url -> (push!(urls, url); true)) == 0
        params = queryparams(URI(only(urls)))
        @test params["l"] == "markdown"
        @test params["code"] == "# Hello"
        redirect_stderr(devnull) do
            @test run_cli([path], _ -> false) == 1
            @test run_cli([path, path]) == 2
            @test run_cli([joinpath(dir, "missing")]) == 1
        end
    end
end
