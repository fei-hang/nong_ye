local assets = {
    Asset("ANIM", "anim/fast_farm_plow.zip"),
    Asset("IMAGE", "images/inventoryimages/fast_farm_plow.tex"),
    Asset("ATLAS", "images/inventoryimages/fast_farm_plow.xml"),
}

local prefabs = {
    "farm_soil_debris",    -- 农田杂物
    "farm_soil",           -- 农田地皮效果
    "dig_up_soil",         -- 挖掘土壤特效
}

-- 开垦单个地皮的函数
local function PlowSingleTile(inst, pt)
    local cx, cy, cz = TheWorld.Map:GetTileCenterPoint(pt:Get())

    local obj = SpawnPrefab("farm_plow")
	obj.Transform:SetPosition(cx, cy, cz)

	    -- 消耗耐久度（如果有）
    if inst.components.finiteuses then
        inst.components.finiteuses:Use(1)
    end
    inst:Remove()
end

-- 使用物品时的回调函数
local function OnUse(inst, doer, target, pos)
    if not doer or not pos then
        return false
    end
    
    -- 消耗耐久度（如果有）
    if inst.components.finiteuses then
        inst.components.finiteuses:Use(1)
    end
    
    -- 计算4格位置（十字形：上、下、左、右）
    local positions = {
        pos,                                    -- 中心
        pos + Vector3(0, 0, 4),                                    -- 中心
        pos + Vector3(0, 0, -4),                                    -- 中心

        pos + Vector3(4, 0, 0),                 -- 右（4个单位=1格地皮）
        pos + Vector3(-4, 0, 0),                -- 左

        pos + Vector3(4, 0, 4),                 -- 
        pos + Vector3(-4, 0, 4),                 -- 

        pos + Vector3(4, 0, -4), 
        pos + Vector3(-4, 0, -4), 

    }
    
    local plowed_count = 0
    for _, pt in ipairs(positions) do
        if PlowSingleTile(inst, pt) then
            plowed_count = plowed_count + 1
        end
    end
    
    -- 播放音效
    if plowed_count > 0 then
        inst.SoundEmitter:PlaySound("dontstarve/wilson/use_gem")
    end
    
    -- 如果全部开垦完成，移除物品（一次性使用）
    -- 如果想做成多次使用，注释掉下面这行并启用finiteuses组件
    inst:Remove()
    
    return true
end

-- 实体创建函数
local function fn()
    local inst = CreateEntity()

    -- 基础组件
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    -- 设置物理（可放在地上）
    MakeInventoryPhysics(inst)

    -- 设置动画（使用原版耕地机动画）
    inst.AnimState:SetBank("fast_farm_plow")
    inst.AnimState:SetBuild("fast_farm_plow")
    inst.AnimState:PlayAnimation("idle")

    -- 设置物品栏贴图
    inst:AddTag("farm_plow_item")
    inst:AddTag("farm_plow")

    -- 放大到 1.5 倍（可根据需要调整数值）
    inst.Transform:SetScale(0.3, 0.3, 0.3)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    
    inst:AddComponent("inspectable")
    
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "fast_farm_plow"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/fast_farm_plow.xml"
    inst.components.inventoryitem:SetOnDroppedFn(function(inst)
        inst.AnimState:PlayAnimation("idle")
    end)

    -- 部署组件（右键点击地面使用）
    inst:AddComponent("deployable")
    inst.components.deployable:SetDeployMode(DEPLOYMODE.CUSTOM)
    inst.components.deployable.ondeploy = function(inst, pt, deployer, rot)
        return OnUse(inst, deployer, nil, pt)
    end
    inst.components.deployable:SetDeployMode(DEPLOYMODE.ANYWHERE)
    inst.components.deployable:SetDeploySpacing(DEPLOYSPACING.NONE)

    -- 可燃烧
    MakeSmallBurnable(inst, TUNING.MED_BURNTIME)
    MakeSmallPropagator(inst)

    -- 可作祟
    MakeHauntableLaunch(inst)

    return inst
end



return Prefab("fast_farm_plow", fn, assets, prefabs)