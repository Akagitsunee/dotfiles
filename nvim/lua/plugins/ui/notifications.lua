-- ============================================================================
-- Notifications
-- ============================================================================
-- Messages and the cmdline are drawn by Neovim's native ui2 (config/init.lua).
-- snacks.notifier takes over vim.notify, so plugin notifications stack as
-- toasts in the top-right corner and stay searchable afterwards.
return {
  'folke/snacks.nvim',
  opts = {
    notifier = {
      enabled = true,
      timeout = 3000,
      style = 'compact',
      top_down = true,
    },
  },
  keys = {
    {
      '<leader>un',
      function()
        Snacks.picker.notifications()
      end,
      desc = 'Notification history',
    },
    {
      '<leader>uN',
      function()
        Snacks.notifier.hide()
      end,
      desc = 'Dismiss notifications',
    },
  },
}

-- vim: ts=2 sts=2 sw=2 et
