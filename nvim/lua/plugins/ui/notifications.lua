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
