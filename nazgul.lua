SNAP_POINTS = {
  {
    position = {
      x = -0.04161887988448143,
      y = 0.20932565629482269,
      z = 0.72630321979522705
    },
    rotation = {
      x = -1.8489874946681084e-06,
      y = 359.95547485351563,
      z = 3.2349967113987077e-06
    },
    rotation_snap = true,
    tags = {
      "Power Token"
    },
    token_guid = ""
  }
}

function getPowerTokenGuid()
    for _, snap in ipairs(SNAP_POINTS) do
        if snap.token_guid ~= "" then
            return snap.token_guid
        end
    end
    return nil
end