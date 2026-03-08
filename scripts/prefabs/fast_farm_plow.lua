local assets = {
    Asset("ANIM", "anim/fast_farm_plow.zip"),
    Asset("IMAGE", "images/inventoryimages/fast_farm_plow.tex"),
    Asset("ATLAS", "images/inventoryimages/fast_farm_plow.xml"),
}

-- 农田杂物
-- 农田地皮效果
-- 挖掘土壤特效
local prefabs = {
    "farm_soil_debris",
    "farm_soil",
    "dig_up_soil",
}

-- 开垦单个地皮的函数
local function PlowSingleTile(inst, pt)
    -- 获取地皮中心点坐标
    local cx, cy, cz = TheWorld.Map:GetTileCenterPoint(pt:Get())

    -- 生成耕地机预制体
    local obj = SpawnPrefab("farm_plow")
    -- 设置耕地机位置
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
    
    -- 计算 9 格位置（3x3 区域）
    local positions = {
        -- 中心位置
        pos,
        -- 后方（4 个单位=1 格地皮）
        pos + Vector3(0, 0, 4),
        -- 前方
        pos + Vector3(0, 0, -4),

        -- 右侧
        pos + Vector3(4, 0, 0),
        -- 左侧
        pos + Vector3(-4, 0, 0),

        -- 右后
        pos + Vector3(4, 0, 4),
        -- 左后
        pos + Vector3(-4, 0, 4),

        -- 右前
        pos + Vector3(4, 0, -4),
        -- 左前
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
    
    -- 移除物品（一次性使用）
    -- 如果想做成多次使用，注释掉下面这行并启用 finiteuses 组件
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

    -- 缩小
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