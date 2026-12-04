import sys
import os

# Додаємо поточну директорію папки app до шляхів імпорту
current_dir = os.path.dirname(os.path.abspath(__file__))
if current_dir not in sys.path:
    sys.path.insert(0, current_dir)

# Також додаємо батьківську папку проєкту
parent_dir = os.path.abspath(os.path.join(current_dir, '..'))
if parent_dir not in sys.path:
    sys.path.insert(0, parent_dir)

# Імпортуємо безпосередньо з my_project
from my_project import create_app

print("--- Запуск додатку... ---")

app = create_app()

if __name__ == '__main__':
    print("--- Сервер стартує на порту 5000 ---")
    app.run(host='127.0.0.1', port=5000, debug=True)