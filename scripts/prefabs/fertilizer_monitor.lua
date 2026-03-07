-- 定义全局变量（供其他脚本调用）
-- 在文件顶部定义本地变量，导出到全局
FERTILIZER_MONITOR = {
    is_active = false,
    target_tile = nil,
    player = nil,
    update_interval = 0.1,
}

local assets = {
    Asset("ATLAS", "images/inventoryimages/fertilizer_monitor.xml"),
    Asset("IMAGE", "images/inventoryimages/fertilizer_monitor.tex"),

    Asset("ANIM", "anim/fertilizer_monitor.zip"),
}



function GetTileNutrients(x, z)
    -- 获取地皮坐标
    local tx, tz = TheWorld.Map:GetTileCoordsAtPoint(x, 0, z)
    
    -- 通过 farming_manager 组件获取营养值
    if TheWorld.components.farming_manager then
        local growth_formula, compost, manure = TheWorld.components.farming_manager:GetTileNutrients(tx, tz)
        
        if compost then
            return {
                compost = compost or 0,      -- 堆肥 (Compost)
                growth_formula = growth_formula or 0, -- 生长配方 (Growth Formula)
                manure = manure or 0        -- 粪便 (Manure)
            }
        end
    end
    
    return nil
end

local function onspellcast(inst, target, pos, doer)
    -- 施法时让角色说话
    local x, y, z = doer.Transform:GetWorldPosition()
    local fert_data = GetTileNutrients(x, z)
    if doer.components.talker and fert_data then
        doer.components.talker:Say(string.format("肥料值：催长剂:%d 堆肥:%d 粪肥:%d", fert_data.growth_formula, fert_data.compost, fert_data.manure), 4)
    end
end

-- 创建肥料显示器帽子物品
local function CreateFertilizerMonitor()

    local inst = CreateEntity()
    -- 基础组件
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)
    -- 设置物品栏贴图
    -- inst:AddTag("farm_plow_item")
    -- inst:AddTag("farm_plow")

    -- 关键：设置地面显示的动画和精灵集
    inst.AnimState:SetBank("fertilizer_monitor")       -- 动画库名（和build/anim里的bank一致）
    inst.AnimState:SetBuild("fertilizer_monitor")      -- 精灵集名（对应myrock.build）
    inst.AnimState:PlayAnimation("idle")
    -- 放大到 1.5 倍（可根据需要调整数值）
    inst.Transform:SetScale(5, 5, 5)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "fertilizer_monitor"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/fertilizer_monitor.xml"
    inst.components.inventoryitem:SetOnDroppedFn(function(inst)
        inst.AnimState:PlayAnimation("idle")
    end)

    inst:AddComponent("spellcaster")
    inst.components.spellcaster:SetSpellFn(onspellcast)
    -- 在物品栏可使用
    inst.components.spellcaster.canusefrominventory = true

    return inst
end


return Prefab("fertilizer_monitor", CreateFertilizerMonitor, assets, {
    "farm_soil_debris",    -- 农田杂物
    "farm_soil",           -- 农田地皮效果
    "dig_up_soil",         -- 挖掘土壤特效
})



