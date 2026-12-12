-- devix-bridge · karakterler · devix-core (sunucu)
local Bridge, U = ...
local core = exports['devix-core']

-- devix-core listesi qb satırıdır: { citizenid, cid (yuva), charinfo, money, job, gang, position, last_played }
local function jobView(job)
    job = type(job) == 'table' and job or {}
    local grade = type(job.grade) == 'table' and job.grade or {}
    local name = job.name or 'unemployed'
    local level = tonumber(grade.level) or 0
    local label, gradeLabel = job.label, grade.name
    if not label or not gradeLabel then
        -- taşınmış eski kayıtta etiket yoksa güncel tanımdan
        local def = (core:GetJobs() or {})[name]
        local g = def and def.grades and (def.grades[level] or def.grades[tostring(level)])
        label = label or (def and def.label) or name
        gradeLabel = gradeLabel or (g and g.label) or ''
    end
    return { name = name, label = label, grade = level, gradeLabel = gradeLabel }
end

local function position(p)
    if type(p) == 'table' and tonumber(p.x) then return { x = p.x, y = p.y, z = p.z, w = p.w or 0.0 } end
end

local M = {}

function M.GetCharacters(src)
    local list, max = core:ListCharacters(src)
    local out = {}
    for i = 1, #(list or {}) do
        local c = list[i]
        local ci, money = c.charinfo or {}, c.money or {}
        out[i] = {
            cid = c.citizenid, slot = c.cid,
            firstname = ci.firstname, lastname = ci.lastname, birthdate = ci.birthdate,
            gender = tonumber(ci.gender) == 1 and 1 or 0, nationality = ci.nationality,
            job = jobView(c.job),
            cash = money.cash or 0, bank = money.bank or 0,
            lastPlayed = c.last_played, position = position(c.position),
        }
    end
    return out, max
end

function M.LoginCharacter(src, cid, spawn)
    return core:LoadCharacter(src, cid, spawn)
end

-- data: firstname, lastname, birthdate (YYYY-MM-DD), gender (0/1), nationality, slot
function M.CreateCharacter(src, data, spawn, maxSlots)
    return core:CreateCharacter(src, data, spawn, maxSlots)
end

function M.DeleteCharacter(src, cid)
    return core:DeleteCharacter(src, cid) == true
end

function M.LogoutCharacter(src)
    return core:Logout(src) == true
end

-- devix-core karakter listesini kendisi gönderir ve doğmayı kendisi yapar
M.FrameworkSpawns = true

return M
