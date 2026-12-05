-- =====================================================================================================
-- TITLE: vtsls.lua
-- ABOUT: settings of vtsls (typescript)
-- =====================================================================================================

return {
  settings = {
    typescript = {
      preferences = {
        useLabelDetailsInCompletionEntries = true,
        includeCompletionsForImportStatements = true,
      },
    },
    javascript = {
      preferences = {
        useLabelDetailsInCompletionEntries = true,
        includeCompletionsForImportStatements = true,
      },
    },
    vtsls = {
      experimental = {
        completion = {
          enableServerSideFuzzyMatch = true,
          entriesLimit = 50,
        },
      },
    },
  },
}
