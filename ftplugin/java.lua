
-- JDTLS (Java LSP) configuration
local home = vim.env.HOME -- Get the home directory
local jdtls = require("jdtls")
local project_name = vim.fn.fnamemodify(vim.fn.getcwd(), ":p:h:t")
local workspace_dir = home .. "/jdtls-workspace/" .. project_name

local platform = require("core.platform")
local bundles = {}

local function glob_jars(pattern)
  return vim.fn.glob(pattern, 1, 1)
end

local function add_java_test_bundles(server_dir)
  local excluded = {
    ["com.microsoft.java.test.runner-jar-with-dependencies.jar"] = true,
    ["jacocoagent.jar"] = true,
  }

  for _, jar in ipairs(glob_jars(server_dir .. "/*.jar")) do
    local filename = vim.fn.fnamemodify(jar, ":t")

    if not excluded[filename] then
      table.insert(bundles, jar)
    end
  end
end

local system_os = ""

-- Determine OS
if vim.fn.has("mac") == 1 then
  system_os = "mac"
elseif vim.fn.has("unix") == 1 then
  system_os = "linux"
elseif vim.fn.has("win32") == 1 or vim.fn.has("win64") == 1 then
  system_os = "win"
else
  print("OS not found, defaulting to 'linux'")
  system_os = "linux"
end

local java_home = vim.env.JAVA_HOME

if not java_home or java_home == "" then
  java_home = "/usr/lib/jvm/java-21-openjdk"
end

local jdtls_cmd

if platform.is_nixos then
  local executable = vim.env.JDTLS_EXECUTABLE

  assert(
    executable and vim.fn.executable(executable) == 1,
    "JDTLS_EXECUTABLE is missing or not executable: " .. vim.inspect(executable)
  )

  jdtls_cmd = {
    executable,
  }

  -- Передаём JVM-аргументы, включая Lombok
  for arg in string.gmatch(vim.env.JDTLS_JVM_ARGS or "", "%S+") do
    table.insert(jdtls_cmd, "--jvm-arg=" .. arg)
  end

  vim.list_extend(jdtls_cmd, {
    "-data",
    workspace_dir,
  })
else
  -- Arch Linux: используем Mason
  local mason = home .. "/.local/share/nvim/mason"

  jdtls_cmd = {
    "java",
    "-Declipse.application=org.eclipse.jdt.ls.core.id1",
    "-Dosgi.bundles.defaultStartLevel=4",
    "-Declipse.product=org.eclipse.jdt.ls.core.product",
    "-Dlog.protocol=true",
    "-Dlog.level=ALL",
    "-javaagent:" .. mason .. "/share/jdtls/lombok.jar",
    "-Xmx4g",
    "--add-modules=ALL-SYSTEM",
    "--add-opens", "java.base/java.util=ALL-UNNAMED",
    "--add-opens", "java.base/java.lang=ALL-UNNAMED",
    "-jar",
    mason .. "/share/jdtls/plugins/org.eclipse.equinox.launcher.jar",
    "-configuration",
    mason .. "/packages/jdtls/config_" .. system_os,
    "-data",
    workspace_dir,
  }
end

if platform.is_nixos then
  -- NixOS
  vim.list_extend(
    bundles,
    glob_jars(vim.env.JDTLS_DEBUG_SERVER .. "/com.microsoft.java.debug.plugin-*.jar")
  )

  add_java_test_bundles(vim.env.JDTLS_TEST_SERVER)
else
  -- Arch Linux / Mason
  local mason = home .. "/.local/share/nvim/mason"

  vim.list_extend(
    bundles,
    glob_jars(mason .. "/share/java-debug-adapter/com.microsoft.java.debug.plugin*.jar")
  )

  add_java_test_bundles(mason .. "/share/java-test")
end

-- See `:help vim.lsp.start_client` for an overview of the supported `config` options.
local config = {
  -- The command that starts the language server
  -- See: https://github.com/eclipse/eclipse.jdt.ls#running-from-the-command-line
  cmd = jdtls_cmd,

  -- This is the default if not provided, you can remove it. Or adjust as needed.
  -- One dedicated LSP server & client will be started per unique root_dir
  root_dir = require("jdtls.setup").find_root({ ".git", "mvnw", "pom.xml", "build.gradle" }),

  -- Here you can configure eclipse.jdt.ls specific settings
  -- See https://github.com/eclipse/eclipse.jdt.ls/wiki/Running-the-JAVA-LS-server-from-the-command-line#initialize-request
  settings = {
    java = {
      -- TODO Replace this with the absolute path to your main java version (JDTLS requires JDK 21 or higher)
      home = java_home,
      eclipse = {
        downloadSources = true,
      },
      configuration = {
        updateBuildConfiguration = "interactive",
        -- TODO Update this by adding any runtimes that you need to support your Java projects and removing any that you don't have installed
        -- The runtimes' name parameter needs to match a specific Java execution environments.  See https://github.com/eclipse-jdtls/eclipse.jdt.ls/wiki/Running-the-JAVA-LS-server-from-the-command-line#initialize-request and search "ExecutionEnvironment".
        runtimes = {
          {
            name = "JavaSE-21",
            path = java_home,
          },
        },
      },
      maven = {
        downloadSources = true,
      },
      implementationsCodeLens = {
        enabled = true,
      },
      referencesCodeLens = {
        enabled = true,
      },
      references = {
        includeDecompiledSources = true,
      },
      signatureHelp = { enabled = true },
      format = {
        enabled = true,
        -- Formatting works by default, but you can refer to a specific file/URL if you choose
        -- settings = {
        --   url = "https://github.com/google/styleguide/blob/gh-pages/intellij-java-google-style.xml",
        --   profile = "GoogleStyle",
        -- },
      },
      completion = {
        favoriteStaticMembers = {
          "org.hamcrest.MatcherAssert.assertThat",
          "org.hamcrest.Matchers.*",
          "org.hamcrest.CoreMatchers.*",
          "org.junit.jupiter.api.Assertions.*",
          "java.util.Objects.requireNonNull",
          "java.util.Objects.requireNonNullElse",
          "org.mockito.Mockito.*",
        },
        importOrder = {
          "java",
          "javax",
          "com",
          "org",
        },
      },
      sources = {
        organizeImports = {
          starThreshold = 9999,
          staticStarThreshold = 9999,
        },
      },
      codeGeneration = {
        toString = {
          template = "${object.className}{${member.name()}=${member.value}, ${otherMembers}}",
        },
        useBlocks = true,
      },
    },
  },
  -- Needed for auto-completion with method signatures and placeholders
  capabilities = require("cmp_nvim_lsp").default_capabilities(),
  flags = {
    allow_incremental_sync = true,
  },
  init_options = {
    -- References the bundles defined above to support Debugging and Unit Testing
    bundles = bundles,
    extendedClientCapabilities = jdtls.extendedClientCapabilities,
  },
}

vim.keymap.set("n", '<leader>oi', function()
  if vim.bo.filetype == 'java' then
    require('jdtls').organize_imports();
  end
end)

vim.keymap.set("n", '<leader>jc', function()
  if vim.bo.filetype == 'java' then
    require('jdtls').add_javadoc_comment();
  end
end)

vim.keymap.set("n", '<leader>up', function()
  if vim.bo.filetype == 'java' then
    require('jdtls').update_projects_config();
  end
end)

vim.keymap.set("n", '<leader>tc', function()
  if vim.bo.filetype == 'java' then
    require('jdtls').test_class();
  end
end)

vim.keymap.set("n", '<leader>tm', function()
  if vim.bo.filetype == 'java' then
    require('jdtls').test_nearest_method();
  end
end)
-- Needed for debugging
config["on_attach"] = function(client, bufnr)
  jdtls.setup_dap({ hotcodereplace = "auto" })
  require("jdtls.dap").setup_dap_main_class_configs()
end

-- This starts a new client & server, or attaches to an existing client & server based on the `root_dir`.
jdtls.start_or_attach(config)
