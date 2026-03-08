-- 肥料监视器全局配置表
-- 供其他脚本调用
FERTILIZER_MONITOR = {
    is_active = false,
    target_tile = nil,
    player = nil,
    update_interval = 0.1,
}

local assets = {
    -- 肥料监视器图集
    Asset("ATLAS", "images/inventoryimages/fertilizer_monitor.xml"),
    -- 肥料监视器贴图
    Asset("IMAGE", "images/inventoryimages/fertilizer_monitor.tex"),
    -- 肥料监视器动画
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
                -- 堆肥 (Compost)
                compost = compost or 0,
                -- 生长配方 (Growth Formula)
                growth_formula = growth_formula or 0,
                -- 粪便 (Manure)
                manure = manure or 0
            }
        end
    end
    
    return nil
end

local function onspellcast(inst, target, pos, doer)
    -- 获取角色位置
    local x, y, z = doer.Transform:GetWorldPosition()
    -- 获取该位置的肥料数据
    local fert_data = GetTileNutrients(x, z)
    -- 施法时让角色说话显示肥料值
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

    -- 动画库名（和 build/anim 里的 bank 一致）
    -- 精灵集名（对应 myrock.build）
    inst.AnimState:SetBank("fertilizer_monitor")
    inst.AnimState:SetBuild("fertilizer_monitor")
    inst.AnimState:PlayAnimation("idle")
    -- 缩小
    inst.Transform:SetScale(0.3, 0.3, 0.3)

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
    -- 农田杂物
    -- 农田地皮效果
    -- 挖掘土壤特效
    "farm_soil_debris",
    "farm_soil",
    "dig_up_soil",
})



