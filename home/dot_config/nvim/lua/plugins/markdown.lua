return {
  "mfussenegger/nvim-lint",
  opts = function(_, opts)
    -- 長い行は画面上で折り返すので，エディタでは行長の警告だけを省く．
    local name = "markdownlint-cli2"
    opts.linters[name] = require("lint.util").wrap(require("lint").linters[name], function(diagnostic)
      if not diagnostic.message:match("^error MD013/") then
        return diagnostic
      end
    end)
  end,
}
