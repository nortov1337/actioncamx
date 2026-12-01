local strings = {
    en = {
        overview = "Overview", demo_desc = "Interface components · settings are for demonstration", demo_toggle = "Example switch", demo_option = "Additional option", demo_intensity = "Intensity", demo_smooth = "Smoothness", demo_primary = "Primary button", demo_button = "Button",
        camera = "Camera", movement = "Movement", other = "Other", language = "Language",
        camera_desc = "Head-mounted camera settings", movement_desc = "Adjust camera motion",
        enabled = "Enable camera", fov = "Field of view", pause = "Pause for physgun and toolgun",
        motion = "Movement strength", roll = "Roll strength", smooth = "Smoothing speed",
        open = "Open Action Cam X menu", select_language = "Select language"
    },
    ru = {
        overview = "Обзор", demo_desc = "Компоненты интерфейса · настройки демонстрационные", demo_toggle = "Пример переключателя", demo_option = "Дополнительная опция", demo_intensity = "Интенсивность", demo_smooth = "Плавность", demo_primary = "Основная кнопка", demo_button = "Обычная кнопка",
        camera = "Камера", movement = "Движение", other = "Прочее", language = "Язык",
        camera_desc = "Настройки головной камеры", movement_desc = "Настройка движения камеры",
        enabled = "Включить камеру", fov = "Угол обзора", pause = "Отключать для физгана и тулгана",
        motion = "Сила движения", roll = "Сила наклона", smooth = "Скорость сглаживания",
        open = "Открыть меню Action Cam X", select_language = "Выберите язык"
    }
}

function ActionCamX.T(key)
    local lang = ActionCamX.Settings.language:GetString()
    return (strings[lang] or strings.en)[key] or strings.en[key] or key
end
