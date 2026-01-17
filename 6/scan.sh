#!/bin/bash

# Файл для сохранения структуры
OUTPUT_FILE="directory_structure.txt"

# Получаем текущую директорию
CURRENT_DIR=$(pwd)

echo "Текущая директория: $CURRENT_DIR"
echo "Создание структуры папок и файлов..."
echo ""

# Создаем заголовок для вывода
echo "Структура директории: $CURRENT_DIR" | tee "$OUTPUT_FILE"
echo "Дата создания: $(date)" | tee -a "$OUTPUT_FILE"
echo "==========================================" | tee -a "$OUTPUT_FILE"

# Функция для отображения структуры с отступами
list_structure() {
    local dir="$1"
    local indent="$2"
    
    for item in "$dir"/*; do
        # Пропускаем некорректные ссылки
        [ -e "$item" ] || continue
        
        # Получаем только имя файла/папки
        local name=$(basename "$item")
        
        # Определяем тип элемента
        if [ -d "$item" ]; then
            echo "${indent}📁 $name/" | tee -a "$OUTPUT_FILE"
            list_structure "$item" "$indent    "
        elif [ -f "$item" ]; then
            echo "${indent}📄 $name" | tee -a "$OUTPUT_FILE"
        elif [ -L "$item" ]; then
            echo "${indent}🔗 $name -> $(readlink "$item")" | tee -a "$OUTPUT_FILE"
        fi
    done
}

# Основной вызов функции
list_structure "$CURRENT_DIR" ""

echo ""
echo "Структура сохранена в файл: $OUTPUT_FILE"
echo ""

# Альтернативный вариант с помощью tree (если установлен)
if command -v tree &> /dev/null; then
    echo "Дополнительный вывод с помощью команды tree:"
    echo "=========================================="
    tree "$CURRENT_DIR"
    
    # Также сохраняем в файл
    tree "$CURRENT_DIR" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    echo "Дополнительная информация добавлена с помощью tree" >> "$OUTPUT_FILE"
else
    echo "Для более детального отображения установите 'tree' командой:"
    echo "sudo apt-get install tree  # для Ubuntu/Debian"
    echo "или"
    echo "brew install tree          # для macOS"
fi
