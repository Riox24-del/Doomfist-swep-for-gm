SWEP.Base = "weapon_base"

SWEP.PrintName = "Doomfist"
SWEP.Author = "Riox24"
SWEP.Instructions = "Usa el puño para golpear"
SWEP.Category = "Doomfist"

SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

function SWEP:Initialize()
    self:SetHoldType("fist")
end

-- 💥 Ataque normal (MOUSE1 - Clic izquierdo)
function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.5)

    local owner = self:GetOwner()
    if not IsValid(owner) then return end

    owner:SetAnimation(PLAYER_ATTACK1)
    self:SendWeaponAnim(ACT_VM_HITCENTER)

    local tr = util.TraceHull({
        start = owner:GetShootPos(),
        endpos = owner:GetShootPos() + owner:GetAimVector() * 60,
        filter = owner,
        mins = Vector(-10, -10, -10),
        maxs = Vector(10, 10, 10),
        mask = MASK_SHOT_HULL
    })

    if tr.Hit then
        local hitEnt = tr.Entity
        if IsValid(hitEnt) then
            -- Aplica daño
            local dmg = DamageInfo()
            dmg:SetDamage(25)
            dmg:SetAttacker(owner)
            dmg:SetInflictor(self)
            dmg:SetDamageType(DMG_CLUB)
            hitEnt:TakeDamageInfo(dmg)

            -- Aplica empuje al enemigo
            if hitEnt:IsPlayer() or hitEnt:IsNPC() then
                local pushForce = 500
                local dir = (hitEnt:GetPos() - owner:GetPos()):GetNormalized()
                hitEnt:SetVelocity(dir * pushForce + Vector(0, 0, 300))
            end

            self:EmitSound("physics/body/body_medium_impact_hard" .. math.random(1, 6) .. ".wav")
        end
    else
        self:EmitSound("weapons/slam/throw.wav")
    end
end

-- 🔥 **Uppercut (MOUSE2 - Clic derecho)**
function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 1)

    local owner = self:GetOwner()
    if not IsValid(owner) then return end

    owner:SetAnimation(PLAYER_ATTACK1)
    self:SendWeaponAnim(ACT_VM_HITCENTER)

    -- Te impulsa hacia arriba 🚀
    local uppercutForce = Vector(0, 0, 500)
    owner:SetVelocity(owner:GetVelocity() + uppercutForce)

    -- Verifica si hay enemigos enfrente
    local tr = util.TraceHull({
        start = owner:GetShootPos(),
        endpos = owner:GetShootPos() + owner:GetAimVector() * 50,
        filter = owner,
        mins = Vector(-10, -10, -10),
        maxs = Vector(10, 10, 10),
        mask = MASK_SHOT_HULL
    })

    if tr.Hit then
        local hitEnt = tr.Entity
        if IsValid(hitEnt) then
            -- Aplica daño mayor
            local dmg = DamageInfo()
            dmg:SetDamage(35)
            dmg:SetAttacker(owner)
            dmg:SetInflictor(self)
            dmg:SetDamageType(DMG_CLUB)
            hitEnt:TakeDamageInfo(dmg)

            -- Impulsa al enemigo más alto
            if hitEnt:IsPlayer() or hitEnt:IsNPC() then
                hitEnt:SetVelocity(Vector(0, 0, 600))
            end

            self:EmitSound("physics/body/body_medium_impact_hard" .. math.random(1, 6) .. ".wav")
        end
    end

    self:EmitSound("npc/combine_soldier/gear5.wav") -- Sonido de uppercut
end