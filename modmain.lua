-- 加载prefab文件
PrefabFiles = {
    "fast_farm_plow",
    "fertilizer_monitor"
}

-- 设置全局变量
GLOBAL.setmetatable(env, {__index = function(t, k) return GLOBAL.rawget(GLOBAL, k) end})


-- 添加配方（耕地机 + 2个石砖）
AddRecipe2(
    "fast_farm_plow",                    -- 物品名
    {                                    -- 材料
        Ingredient("farm_plow_item", 1),     -- 耕地机
        Ingredient("boards", 10),      -- 石砖（石湫/切石）
    },
    TECH.SCIENCE_ONE,                    -- 科技等级（一本）
    {                                    -- 配方配置
        atlas = "images/inventoryimages/fast_farm_plow.xml",
        image = "fast_farm_plow.tex",
        builder_tag = nil,
        numtogive = 1,
        nounlock = false,
    },
    { "TOOLS", "GARDENING" }             -- 分类：工具和园艺
)

-- 制作配方：3金块+1晶体管+2粪便，农耕1级
AddRecipe2(
    "fertilizer_monitor", 
    {
        Ingredient("livinglog", 1),
        Ingredient("nutrientsgoggleshat", 1),
    },
    TECH.MAGIC_THREE,
    {
        atlas = "images/inventoryimages/fertilizer_monitor.xml",
        image = "fertilizer_monitor.tex",
        builder_tag = nil,
        numtogive = 1,
        nounlock = false,
    },
    { "TOOLS", "GARDENING" }             -- 分类：工具和园艺
)

local lang = "chs"

local lang_path = "strings/" .. lang .. "/strings"
local fallback_path = "strings/chs/strings"

if pcall(require, lang_path) then
    require(lang_path)
else
    require(fallback_path)
end