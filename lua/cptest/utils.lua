local M ={}

M.rev_table = function (t)
    local new_t = {}
    for k, v in pairs(t) do
        new_t[v] = k
    end
    return new_t
end

return M