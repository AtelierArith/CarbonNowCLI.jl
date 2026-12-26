module CarbonNowCLI

using URIs: escapeuri

"""
	open_in_default_browser(url::AbstractString)::Bool

Open the default browser and navigate to `url`
"""
function open_in_default_browser(url::AbstractString)::Bool
    try
        if Sys.isapple()
            Base.run(`open $url`)
            true
        elseif Sys.iswindows() || (Sys.islinux() && haskey(ENV, "WSL_DISTRO_NAME"))
            Base.run(`rundll32.exe url.dll,FileProtocolHandler $url`)
            true
        elseif Sys.islinux()
            Base.run(`xdg-open $url`)
            true
        else
            false
        end
    catch ex
        false
    end
end

function generate_carbon_url(;
    bg::String = "rgba(171,184,195,1)",
    theme::String = "monokai",
    window_theme::String = "night",
    language::String = "julia",
    font_family::String = "seti",
    font_size::Int = 14,
    line_numbers::Bool = false,
    code::String,
)
    query_params = [
        "bg=" * escapeuri(bg),
        "t=" * escapeuri(theme),
        "wt=" * escapeuri(window_theme),
        "l=" * escapeuri(language),
        "fm=" * escapeuri(font_family),
        "fs=$font_size",
        "ln=$(line_numbers ? "true" : "false")",
        "code=" * escapeuri(code),
    ]

    query_string = join(query_params, "&")

    base_url = "https://carbon.now.sh/"
    url = base_url * "?" * query_string

    return url
end

function run_cli(args, open_url = open_in_default_browser)
    if length(args) > 1
        println(stderr, "Usage: julia --project main.jl [path/to/file]")
        return 2
    end
    filename = isempty(args) ? "main.jl" : only(args)
    if !isfile(filename)
        println(stderr, "File not found: ", filename)
        return 1
    end
    code_snippet = join(readlines(filename), '\n')
    extension = lowercase(last(splitext(filename)))
    language = get(Dict(".jl" => "julia", ".toml" => "toml", ".md" => "markdown"), extension, "auto")
    url = generate_carbon_url(language = language, line_numbers = true, code = code_snippet)
    if !open_url(url)
        println(stderr, "Could not open the default browser.")
        return 1
    end
    return 0
end

Base.@ccallable function main()::Cint
    return run_cli(ARGS)
end

end # module CarbonNowCLI
