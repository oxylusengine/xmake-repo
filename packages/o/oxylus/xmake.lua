package("oxylus")
    set_homepage("https://github.com/oxylusengine/Oxylus")
    set_description("Vulkan based game engine")
    set_license("Apache-2.0")

    add_urls("https://github.com/oxylusengine/Oxylus.git")

    local source_dir = os.getenv("OXYLUS_SOURCE_DIR")
    if source_dir and source_dir ~= "" then
        source_dir = path.normalize(source_dir)
        set_sourcedir(source_dir)
        set_policy("package.install_always", true)
        -- include the checkout in the package identity so local builds have their own cache
        add_configs("local_source", {
            description = "Local Oxylus checkout",
            default = source_dir,
            readonly = true,
            type = "string"
        })
    end

    add_versions("v1.0.0", "b0065989683130888eeb036fab8524b854d1ff78")

    set_policy("package.strict_compatibility", true)

    -- C# scripting: OxylusDotNet, the managed SDK a game's C# project builds against, and @oxylus/publish_csharp.
    -- Building it needs the .NET 10 SDK
    add_configs("csharp", {description = "Enable C# scripting", default = true, type = "boolean"})
    add_configs("profile", {description = "Enable tracy profiling", default = false, type = "boolean"})
    add_configs("tests", {description = "Enable tests", default = false, type = "boolean"})
    -- Off skips every rcli run (engine.oxpack, consumer shader packs, asset cooking), for builds
    -- that are only compiled and never run or shipped.
    add_configs("compile_resources", {description = "Run rcli to build shader packs and cook assets", default = true, type = "boolean"})

    add_deps("miniaudio 0.11.25", {system = false})
    add_deps("fastgltf-ox v0.8.0+ox.1", {system = false})
    add_deps("meshoptimizer v1.2", {system = false})
    add_deps("libsdl3 3.4.12", {})
    add_deps("basisu-ox 2.50", {debug = false, system = false})
    add_deps("shader-slang v2026.12.2", {configs = {shared = true}, system = false, private = true})
    add_deps("enet-ox v2.6.5", {configs={test=false,use_more_peers=false}})
    add_deps("flecs v4.1.5")
    add_deps("imgui v1.92.9b-docking", {configs={wchar32=true}})
    add_deps("vk-bootstrap v1.4.354", {debug=false,system=false})
    add_deps("vulkan-headers 1.4.335+0", {system = false})
    add_deps("unordered_dense v4.8.1")
    add_deps("tracy v0.13.1", {configs={code_transfer=true,tracy_enable=false,callstack_inlines=false,on_demand=true,system_tracing=true,exit=true,callstack=true}})
    add_deps("fmt 12.1.0", {configs={shared=false,header_only=false},system=false})
    add_deps("plf_colony v7.41")
    add_deps("simdutf v8.2.0")
    add_deps("joltphysics v5.6.0", {configs={avx2=true,debug_renderer=true,tzcnt=true,sse4_1=true,sse4_2=true,avx=true,rtti=true,lzcnt=true}})
    add_deps("glm 1.0.3", {configs={header_only=true,cxx_standard="20"},system=false})
    add_deps("toml++ v3.4.0")
    add_deps("loguru v2.1.0", {configs={fmt=true},system=false})
    add_deps("simdjson v4.2.4")
    add_deps("svector v1.0.3")
    add_deps("zpp_bits v4.7.1")
    add_deps("zstd v1.5.7", {system = false})
    add_deps("zlib", {system = false})
    add_deps("freetype", {system = false})
    add_deps("rmlui f7b297e2c8fc44c5e85df498dbae91762c0769a5", {configs={shared=false},system=false})

    add_defines(
        "GLM_ENABLE_EXPERIMENTAL",
        "GLM_FORCE_DEPTH_ZERO_TO_ONE",
        { public = true })

    if is_plat("windows") then
        add_defines("_UNICODE", { force = true, public = true  })
        add_defines("UNICODE", { force = true, public = true  })
        add_defines("WIN32_LEAN_AND_MEAN", { force = true, public = true  })
        add_defines("VC_EXTRALEAN", { force = true, public = true  })
        add_defines("NOMINMAX", { force = true, public = true  })
        add_defines("_WIN32", { force = true, public = true  })
        add_defines("_CRT_SECURE_NO_WARNINGS", { force = true, public = true  })
        add_defines("OX_PLATFORM_WINDOWS", { public = true })
    elseif is_plat("linux") then
        add_defines("OX_PLATFORM_LINUX", { public = true })
    elseif is_plat("macosx") then
        add_defines("OX_PLATFORM_MACOSX", { public = true })
    end

    if is_mode("debug")  then
        add_defines("OX_DEBUG", { public = true })
        add_defines("_DEBUG", { public = true })
    elseif is_mode("release") or is_mode("releasedbg") then
        add_defines("OX_RELEASE", { public = true })
        add_defines("NDEBUG", { public = true })
    elseif is_mode("dist") then
        add_defines("OX_DISTRIBUTION", { public = true })
        add_defines("NDEBUG", { public = true })
    end

    if is_plat("windows") then
        add_cxxflags(
            "/permissive-",
            "/EHsc",
            "/bigobj",
            "-wd4100",
            "/Zc:preprocessor",
            { public = true })
    end

    on_load(function (package)
        local local_source = package:config("local_source")
        if local_source then
            assert(path.is_absolute(local_source), "OXYLUS_SOURCE_DIR must be an absolute path")
            assert(os.isfile(path.join(local_source, "Oxylus", "xmake.lua")),
                "OXYLUS_SOURCE_DIR must point to an Oxylus checkout")
            -- keep branch selection compatible with consumers, then use the checkout directly
            package:set("urls", {})
        end

        -- OxylusDotNet needs the engine after it for single pass linkers, and ResourceCompiler is rcli's alone
        -- vir's logging macros use __VA_OPT__, which MSVC's traditional preprocessor rejects. clang-cl takes the flag
        -- too, and ignores it
        package:add("deps", "vir 2026.12.10.1", {
            debug = package:is_debug(),
            system = false,
            configs = {cxflags = package:is_plat("windows") and "/Zc:preprocessor" or nil},
        })

        if package:config("csharp") then
            package:add("defines", "OX_DOTNET")
            package:add("links", "OxylusDotNet")
        end
        package:add("links", "Oxylus")
        -- rmlui lists its libraries in name order, the core before the debugger Oxylus links, which a single pass linker
        -- (ld.bfd) can't resolve. Oxylus is named too, the sort would otherwise move the debugger ahead of it
        package:add("linkorders", {"Oxylus", "rmlui_debugger", "rmlui"})
    end)

    on_install(function (package)
        local configs = {}
        configs.profile = package:config("profile")
        configs.tests = package:config("tests")
        -- only passed when off, sources from before the option existed reject it
        if not package:config("compile_resources") then
            configs.compile_resources = false
        end
        if not package:config("csharp") then
            configs.csharp = false
        end
        configs.editor = false
        local xmake = import("package.tools.xmake")
        local install_options = {}
        if package:config("local_source") then
            -- keep incremental builds and their configuration out of the engine checkout
            local build_dir = path.join(package:cachedir(), package:buildhash())
            install_options.builddir = path.join(build_dir, "build")
            install_options.envs = xmake.buildenvs(package)
            install_options.envs.XMAKE_CONFIGDIR = build_dir
        end
        xmake.install(package, configs, install_options)
        os.cp("Oxylus/include", package:installdir())
        if package:config("csharp") then
            -- file by file, a directory copy would replace the engine's own include/Scripting
            os.cp("OxylusScriptingDotNet/include/**.hpp", package:installdir("include"), {rootdir = "OxylusScriptingDotNet/include"})
            -- @oxylus/publish_csharp drives dotnet through the engine's own helpers
            os.cp("xmake/dotnet.lua", package:installdir("xmake"))
        end

        local shader_dst = package:installdir("shared", "shaders")
        os.mkdir(shader_dst)

        -- Consumers compiling their own shaders need the engine modules they import
        -- (common, gpu, <fullscreen.slang>, ...). @oxylus/compile_shaders hands this
        -- directory to rcli as an extra search path.
        local shader_src_dst = package:installdir("shared", "shader_sources")
        os.mkdir(shader_src_dst)
        os.cp("Oxylus/src/Render/Shaders/*", shader_src_dst)

        -- rcli is linked with $ORIGIN as its runpath, but libResourceCompiler lands in
        -- lib/, so keep a copy next to the executable to make it runnable from installdir.
        local bindir = package:installdir("bin")
        if package:is_plat("windows") then
            -- rcli must load the same slang runtime it was built against
            local slang_dir = package:dep("shader-slang"):installdir()
            os.cp(path.join(slang_dir, "lib", "slang-compiler.dll"), bindir)
            os.cp(path.join(slang_dir, "modules", "*.dll"), bindir)
        else
            os.trycp(path.join(package:installdir("lib"), "libResourceCompiler.*"), bindir)
        end

        -- Renderer::init loads a compiled engine.oxpack, so build it here. Consumers get this
        -- prebuilt; their own shaders go through @oxylus/compile_shaders into a separate pack.
        if package:config("compile_resources") and not package:is_cross() then
            os.vrunv(path.join(bindir, "rcli"), {
                "--config", path.absolute("OxylusEditor/Assets/engine.toml"),
                "--output", path.join(shader_dst, "engine.oxpack"),
            })
        end
    end)
