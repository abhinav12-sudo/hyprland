-- Move a file to the trash (single quotes in the path are escaped for the shell)
local function trash(path)
  os.execute("gio trash '" .. path:gsub("'", "'\\''") .. "'")
end

-- Viewer mode: Delete trashes the photo and moves to the next one
swayimg.viewer.on_key("Delete", function()
  local img = swayimg.viewer.get_image()
  if img then
    trash(img.path)
    swayimg.viewer.switch_image("next")
  end
end)

-- Gallery mode: Delete trashes the selected photo
swayimg.gallery.on_key("Delete", function()
  local img = swayimg.gallery.get_image()
  if img then trash(img.path) end
end)

-- Left/Right arrows switch photos in viewer mode
swayimg.viewer.on_key("Left",  function() swayimg.viewer.switch_image("prev") end)
swayimg.viewer.on_key("Right", function() swayimg.viewer.switch_image("next") end)
