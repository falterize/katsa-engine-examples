local Conf = {
    server = 'server.main', -- the dedicated server entry used by --server
    version = '1.0.9a',
    nodes = { 'vehicle' },
    plugins = { pathfinding = true, mediaDevices = true }, -- NavMap3D node; the microphone of voice chat
    cameraButtons = false, -- no UP/DOWN: the chase camera is orbited by dragging
    input = { talk = { 'key:v' } }, -- push-to-talk
}

return Conf
