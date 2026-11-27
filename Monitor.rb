#!/usr/bin/env ruby
require 'net/http'
require 'uri'
require 'fileutils'

# ==========================================
# НАСТРОЙКИ
# Впишите сюда свои сайты для мониторинга
# ==========================================
SITES = [
  "https://example.com",
  "https://google.com"
]

# Папка автозагрузки Windows и имя bat-файла
STARTUP_FOLDER = File.join(ENV['APPDATA'], 'Microsoft', 'Windows', 'Start Menu', 'Programs', 'Startup')
BAT_NAME = "OpenMySites.bat"

def check_site(url)
  uri = URI.parse(url)
  response = Net::HTTP.get_response(uri)
  code = response.code.to_i
  
  if code == 200
    puts "✅ [#{Time.now.strftime('%H:%M:%S')}] #{url} — OK (200)"
    return true
  else
    puts "🔴 [#{Time.now.strftime('%H:%M:%S')}] #{url} — УПАЛ! Код ответа: #{code}"
    return false
  end
rescue StandardError => e
  puts "💀 [#{Time.now.strftime('%H:%M:%S')}] #{url} — НЕДОСТУПЕН! Ошибка: #{e.message}"
  return false
end

def open_in_browser(urls)
  urls.each do |url|
    system("start #{url}")
    sleep 1
  end
end

# --- Вопрос про автозагрузку ---
puts "=" * 50
print "Хотите, чтобы при запуске компьютера открывались эти сайты? (Y/N): "
answer = gets.chomp.upcase
puts "=" * 50

bat_path = File.join(STARTUP_FOLDER, BAT_NAME)

if answer == 'Y'
  bat_content = SITES.map { |url| "start #{url}" }.join("\n")
  File.write(bat_path, bat_content)
  puts "✅ Автозагрузка ВКЛЮЧЕНА (файл добавлен в папку Startup)."
elsif answer == 'N'
  if File.exist?(bat_path)
    File.delete(bat_path)
    puts "❌ Автозагрузка ОТКЛЮЧЕНА (файл удален из папки Startup)."
  else
    puts "❌ Автозагрузка отключена."
  end
end

# --- Основной цикл мониторинга ---
puts "\n--- Начинаю мониторинг (нажмите Ctrl+C для выхода) ---"

loop do
  puts "\n--- Проверка ---"
  all_ok = true

  SITES.each do |site|
    if !check_site(site)
      all_ok = false
    end
  end

  if !all_ok
    puts "⚠️ Обнаружены проблемы, открываю браузер..."
    open_in_browser(SITES)
  end

  puts "Ожидание 60 секунд..."
  sleep 60
end
