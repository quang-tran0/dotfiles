vim.opt.number = true
vim.opt.cursorline = true
vim.opt.relativenumber = true

vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.expandtab = true

vim.opt.whichwrap:append("<,>,[,],h,l")

vim.filetype.add({
    extension = {
        v = "verilog",
        vh = "verilog",
        sv = "systemverilog",
        svh = "systemverilog",
    },
})

-- Tự đọc lại file khi bị sửa bên ngoài (Claude, git, chezmoi...)
-- Buffer chưa có thay đổi chưa lưu thì reload luôn; nếu có thì nvim hỏi giữ bản nào.
vim.opt.autoread = true
vim.opt.updatetime = 1000 -- CursorHold kích hoạt sau 1s đứng yên (mặc định 4s)
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI" }, {
    callback = function()
        if vim.fn.mode() ~= "c" then
            vim.cmd("checktime")
        end
    end,
})
