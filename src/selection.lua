-- Les deux coins choisis par chaque joueur (baguette ou /area pos1, /area pos2).
local config = require("config")

local S = {}
local coins = {}   -- pseudo en minuscules -> { monde, [1] = { x, y, z }, [2] = { x, y, z } }

local function court(nom) return (nom or ""):gsub("^minecraft:", "") end

function S.est_baguette(joueur)
  return court(joueur:getItemInHand()) == court(config.baguette) and court(config.baguette) ~= ""
    and joueur:hasPermission("area.gerer")
end

function S.coin(joueur, n, x, y, z)
  local cle = joueur:getName():lower()
  local sel = coins[cle]
  local monde = joueur:getWorld()
  -- (des coins pris dans un autre monde sont oubliés)
  if not sel or sel.monde:lower() ~= monde:lower() then
    sel = { monde = monde }
    coins[cle] = sel
  end
  sel[n] = { x = math.floor(x), y = math.floor(y), z = math.floor(z) }
  local texte = string.format("§aCoin %d : %d %d %d", n, sel[n].x, sel[n].y, sel[n].z)
  local a, b = sel[1], sel[2]
  if a and b then
    local taille = (math.abs(a.x - b.x) + 1) * (math.abs(a.y - b.y) + 1) * (math.abs(a.z - b.z) + 1)
    texte = texte .. string.format(" §7(%d blocs, /area creer <nom>)", taille)
  end
  joueur:sendMessage(texte)
end

-- Monde, min et max de la sélection, ou nil
function S.boite(joueur)
  local sel = coins[joueur:getName():lower()]
  if not (sel and sel[1] and sel[2]) then return nil end
  local a, b = sel[1], sel[2]
  return sel.monde,
    { x = math.min(a.x, b.x), y = math.min(a.y, b.y), z = math.min(a.z, b.z) },
    { x = math.max(a.x, b.x), y = math.max(a.y, b.y), z = math.max(a.z, b.z) }
end

function S.oublier(joueur) coins[joueur:getName():lower()] = nil end

return S
