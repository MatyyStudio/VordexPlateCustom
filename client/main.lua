RegisterNetEvent('vordex_plates:client:openMenu', function(method)
    local ped = cache.ped
    local vehicle = GetVehiclePedIsIn(ped, false)

    -- Check if player is in the driver's seat
    if vehicle == 0 or GetPedInVehicleSeat(vehicle, -1) ~= ped then
        lib.notify({title = _U('error_title'), description = _U('no_vehicle'), type = 'error'})
        return
    end

    local currentPlate = GetVehicleNumberPlateText(vehicle)
    currentPlate = string.gsub(currentPlate, '^%s*(.-)%s*$', '%1') -- Remove extra spaces

    -- Open ox_lib input dialog
    local input = lib.inputDialog(_U('menu_title'), {
        {
            type = 'input', 
            label = _U('input_label'), 
            description = _U('input_desc', Config.MaxPlateLength),
            required = true, 
            min = 2, 
            max = Config.MaxPlateLength
        }
    })

    if not input then return end
    local newPlate = string.upper(input[1])

    -- Send request to the server
    lib.callback('vordex_plates:server:changePlate', false, function(success, msg)
        if success then
            SetVehicleNumberPlateText(vehicle, newPlate)
            lib.notify({title = _U('success_title'), description = _U('success') .. newPlate, type = 'success'})
        else
            lib.notify({title = _U('error_title'), description = msg, type = 'error'})
        end
    end, currentPlate, newPlate, VehToNet(vehicle), method)
end)