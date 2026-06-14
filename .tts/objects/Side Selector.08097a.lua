function onLoad()
    self.setVar("originalPosition", self.getPosition())

    self.createButton({
        width = 2400,
        height = 2400,
        color = {0, 0, 0, 0},
        click_function = "flipCoin",
        function_owner = self,
        tooltip = "Side Selector"
    })
    self.createButton({
        width = 2400,
        height = 2400,
        position = {0, 0.3, 0},
        rotation = {0, 0, 180},
        color = {0, 0, 0, 0},
        click_function = "flipCoin",
        function_owner = self,
        tooltip = "Side Selector"
    })
end

function flipCoin()
    self.setPosition(self.getVar("originalPosition"))
    local side = math.random(0, 1)
    self.setRotation({0, 180 * side, side == 0 and 180 or 0})
    self.setLock(false)

    local flipForce = math.random(10, 24)
    local torqueForce = math.random(30, 60)

    -- Random direction for more varied flips
    local torqueDirection = math.random(0,1) > 0.5 and 1 or -1

    self.addForce(Vector(0, flipForce, 0))
    self.addTorque(Vector(torqueForce * torqueDirection, 0, 0))

    -- Check when to snap back to position
    Wait.time(function()
        if self.resting then
            -- Determine final side (heads or tails)
            local upVector = self.getTransformUp()
            local isHeads = upVector.y > 0.9

            -- Snap to clean position
            self.setLock(true)
            self.setPosition(self.getVar("originalPosition"))

            -- Set to perfect 0° (heads) or 180° (tails) rotation
            if isHeads then
                self.setRotation(self.getVar("originalRotation"))
            else
                self.setRotation({
                    self.getVar("originalRotation").x + 180,
                    self.getVar("originalRotation").y,
                    self.getVar("originalRotation").z
                })
            end

            self.setLock(false) -- Re-enable physics for next flip

            local side = isHeads == true and "Fellowship" or "Sauron"
            printToAll(side .. " rolled", 'White')
        else
            -- If not resting, check again in 0.3 seconds
            return 0.3
        end
    end, 1) -- Initial check after 1 second
end