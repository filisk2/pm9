# -*- coding: utf-8 -*-
from flask import Flask, request, jsonify, send_from_directory, session
from flask_cors import CORS
import time
import random
import json

# ============================================================
# НАСТРОЙКА ПРИЛОЖЕНИЯ
# ============================================================
app = Flask(__name__, 
            static_folder='../frontend',
            static_url_path='')

# ВАЖНО: секретный ключ для сессий
app.secret_key = 'my-super-secret-key-12345-very-secure'
app.config['SESSION_COOKIE_HTTPONLY'] = True
app.config['SESSION_COOKIE_SAMESITE'] = 'Lax'

# CORS - разрешаем отправку cookies
CORS(app, origins=["http://127.0.0.1:5000", "http://localhost:5000"], 
     supports_credentials=True)

# ============================================================
# ТЕСТОВЫЕ ДАННЫЕ
# ============================================================
TEST_PRODUCTS = [
    {'id': 1, 'name': 'Вода "Горная" 19л', 'description': 'Природная питьевая вода высшей категории', 
     'price': 350.00, 'image_url': '', 'category_name': 'Вода'},
    {'id': 2, 'name': 'Вода "Артезианская" 19л', 'description': 'Артезианская вода с доставкой на дом', 
     'price': 320.00, 'image_url': '', 'category_name': 'Вода'},
    {'id': 3, 'name': 'Вода "Детская" 5л', 'description': 'Специальная вода для детей', 
     'price': 180.00, 'image_url': '', 'category_name': 'Вода'},
    {'id': 4, 'name': 'Кулер "Aqua-Therm Pro"', 'description': 'Настольный кулер с горячей и холодной водой', 
     'price': 5800.00, 'image_url': '', 'category_name': 'Оборудование'},
    {'id': 5, 'name': 'Кулер "Eco-Cool"', 'description': 'Экономичный кулер для дома и офиса', 
     'price': 3500.00, 'image_url': '', 'category_name': 'Оборудование'},
    {'id': 6, 'name': 'Помпа ручная "Spring"', 'description': 'Универсальная помпа для бутылей 19л', 
     'price': 250.00, 'image_url': '', 'category_name': 'Оборудование'},
    {'id': 7, 'name': 'Помпа электрическая', 'description': 'Автоматическая помпа с сенсорным управлением', 
     'price': 1200.00, 'image_url': '', 'category_name': 'Оборудование'},
    {'id': 8, 'name': 'Подставка для бутыли', 'description': 'Деревянная подставка для бутыли 19л', 
     'price': 500.00, 'image_url': '', 'category_name': 'Оборудование'},
    {'id': 9, 'name': 'Стаканы одноразовые 200шт', 'description': 'Бумажные стаканы для воды', 
     'price': 150.00, 'image_url': '', 'category_name': 'Сопутствующие'},
    {'id': 10, 'name': 'Чай черный 100шт', 'description': 'Пакетированный черный чай', 
     'price': 120.00, 'image_url': '', 'category_name': 'Сопутствующие'},
]

TEST_CATEGORIES = [
    {'id': 1, 'name': 'Вода'},
    {'id': 2, 'name': 'Оборудование'},
    {'id': 3, 'name': 'Сопутствующие'},
]

# ============================================================
# ГЛАВНАЯ СТРАНИЦА
# ============================================================
@app.route('/')
def index():
    return send_from_directory(app.static_folder, 'login.html')

@app.route('/<path:filename>')
def serve_static(filename):
    return send_from_directory(app.static_folder, filename)

# ============================================================
# АУТЕНТИФИКАЦИЯ (С РАБОЧЕЙ СЕССИЕЙ)
# ============================================================
@app.route('/api/login', methods=['POST'])
def login():
    data = request.json
    login = data.get('login', '').strip()
    password = data.get('password', '').strip()
    
    print(f"🔑 Попытка входа: login='{login}', password='{password}'")
    
    # Проверка тестовых аккаунтов
    if login == 'admin' and password == 'AdminKorokNET':
        session['user_id'] = 1
        session['role_id'] = 1
        session['login'] = 'admin'
        print("✅ Вход admin успешен! Сессия:", dict(session))
        return jsonify({'message': 'OK', 'role_id': 1, 'user_id': 1})
    
    if login == 'operator' and password == 'operator123':
        session['user_id'] = 2
        session['role_id'] = 2
        session['login'] = 'operator'
        print("✅ Вход operator успешен! Сессия:", dict(session))
        return jsonify({'message': 'OK', 'role_id': 2, 'user_id': 2})
    
    if login == 'testuser' and password == 'qazqaz123':
        session['user_id'] = 3
        session['role_id'] = 3
        session['login'] = 'testuser'
        print("✅ Вход testuser успешен! Сессия:", dict(session))
        return jsonify({'message': 'OK', 'role_id': 3, 'user_id': 3})
    
    # Для отладки - любой логин/пароль пропускаем
    if login and password:
        session['user_id'] = 999
        session['role_id'] = 3
        session['login'] = login
        print(f"✅ Тестовый вход для '{login}' успешен!")
        return jsonify({'message': 'OK', 'role_id': 3, 'user_id': 999})
    
    print("❌ Неверный логин или пароль")
    return jsonify({'error': 'Неверный логин или пароль'}), 401

@app.route('/api/logout', methods=['POST'])
def logout():
    session.clear()
    print("🔓 Выход выполнен")
    return jsonify({'message': 'OK'})

@app.route('/api/me')
def me():
    user_id = session.get('user_id')
    login = session.get('login', 'guest')
    role_id = session.get('role_id', 3)
    
    print(f"👤 Запрос /me: user_id={user_id}, login={login}")
    
    if not user_id:
        return jsonify({'error': 'Unauthorized'}), 401
    
    return jsonify({
        'id': user_id,
        'login': login,
        'role_id': role_id,
        'role_name': 'admin' if role_id == 1 else 'operator' if role_id == 2 else 'user',
        'phone': '+7 999 111-22-33',
        'email': 'test@mail.ru',
        'address': 'г. Москва, ул. Арбат, д. 3'
    })

@app.route('/api/register', methods=['POST'])
def register():
    data = request.json
    print(f"📝 Регистрация: {data.get('login')}")
    return jsonify({'message': 'Регистрация успешна'}), 201

# ============================================================
# API КАТАЛОГА
# ============================================================
@app.route('/api/catalog')
def catalog():
    print("🔍 Запрос к /api/catalog")
    
    category = request.args.get('category', type=int)
    search = request.args.get('search', '').strip().lower()
    
    items = TEST_PRODUCTS.copy()
    
    if category:
        cat_name = next((c['name'] for c in TEST_CATEGORIES if c['id'] == category), None)
        if cat_name:
            items = [p for p in items if p['category_name'] == cat_name]
    
    if search:
        items = [p for p in items if search in p['name'].lower() or search in p['description'].lower()]
    
    return jsonify({
        'items': items,
        'page': 1,
        'per_page': 20,
        'total': len(items),
        'pages': 1
    })

@app.route('/api/catalog/categories')
def categories():
    print("🔍 Запрос к /api/catalog/categories")
    return jsonify(TEST_CATEGORIES)

# ============================================================
# API ЗАКАЗОВ
# ============================================================
@app.route('/api/orders/my')
def my_orders():
    user_id = session.get('user_id')
    if not user_id:
        return jsonify({'error': 'Unauthorized'}), 401
    
    return jsonify({
        'items': [
            {'id': 1, 'delivery_date': '2026-06-25', 'delivery_time': 'утро', 
             'delivery_address': 'г. Москва, ул. Арбат, д. 3', 
             'total_amount': 1020.00, 'status_name': 'Доставлен', 
             'status_color': '#28a745', 'created_at': '2026-06-20 10:00:00'},
            {'id': 2, 'delivery_date': '2026-06-28', 'delivery_time': 'день', 
             'delivery_address': 'г. Москва, ул. Арбат, д. 3', 
             'total_amount': 350.00, 'status_name': 'Новый', 
             'status_color': '#007bff', 'created_at': '2026-06-26 14:30:00'},
        ],
        'page': 1,
        'per_page': 10,
        'total': 2,
        'pages': 1
    })

@app.route('/api/admin/statuses')
def get_statuses():
    return jsonify([
        {'id': 1, 'name': 'Новый', 'color': '#007bff'},
        {'id': 2, 'name': 'В обработке', 'color': '#ffc107'},
        {'id': 3, 'name': 'В пути', 'color': '#17a2b8'},
        {'id': 4, 'name': 'Доставлен', 'color': '#28a745'},
        {'id': 5, 'name': 'Отменен', 'color': '#dc3545'},
    ])

@app.route('/api/admin/orders')
def admin_orders():
    return jsonify([
        {'id': 1, 'login': 'testuser', 'phone': '+7 999 111-22-33', 
         'delivery_date': '2026-06-25', 'delivery_time': 'утро',
         'delivery_address': 'г. Москва, ул. Арбат, д. 3', 
         'total_amount': 1020.00, 'status_name': 'Доставлен', 
         'status_color': '#28a745'},
        {'id': 2, 'login': 'testuser', 'phone': '+7 999 111-22-33', 
         'delivery_date': '2026-06-28', 'delivery_time': 'день',
         'delivery_address': 'г. Москва, ул. Арбат, д. 3', 
         'total_amount': 350.00, 'status_name': 'Новый', 
         'status_color': '#007bff'},
    ])

@app.route('/api/admin/orders/stats')
def orders_stats():
    return jsonify({
        'by_status': [
            {'id': 1, 'name': 'Новый', 'color': '#007bff', 'count': 1},
            {'id': 2, 'name': 'В обработке', 'color': '#ffc107', 'count': 0},
            {'id': 3, 'name': 'В пути', 'color': '#17a2b8', 'count': 0},
            {'id': 4, 'name': 'Доставлен', 'color': '#28a745', 'count': 1},
        ],
        'totals': {
            'total_orders': 2,
            'total_revenue': 1370.00,
            'avg_order_amount': 685.00,
            'unique_customers': 1
        },
        'daily': []
    })

@app.route('/api/orders/<int:order_id>/status', methods=['PATCH'])
def update_order_status(order_id):
    return jsonify({'message': 'Статус обновлен'})

@app.route('/api/cart', methods=['GET'])
def get_cart():
    return jsonify({'items': [], 'total': 0, 'count': 0})

@app.route('/api/cart', methods=['POST'])
def add_to_cart():
    return jsonify({'message': 'Товар добавлен в корзину'})

@app.route('/api/cart/clear', methods=['POST'])
def clear_cart():
    return jsonify({'message': 'Корзина очищена'})

@app.route('/api/orders', methods=['POST'])
def create_order():
    return jsonify({'message': 'Заказ создан', 'order_id': 1})

@app.route('/api/products/<int:product_id>')
def get_product(product_id):
    for p in TEST_PRODUCTS:
        if p['id'] == product_id:
            return jsonify(p)
    return jsonify({'error': 'Товар не найден'}), 404

# ============================================================
# ПРОВЕРКА СЕССИИ
# ============================================================
@app.route('/api/check-session')
def check_session():
    return jsonify({
        'session': dict(session),
        'user_id': session.get('user_id'),
        'login': session.get('login')
    })

# ============================================================
# ЗАПУСК
# ============================================================
if __name__ == '__main__':
    print("=" * 60)
    print("🚀 СЕРВЕР ЗАПУЩЕН")
    print("📁 Откройте: http://127.0.0.1:5000/login.html")
    print("")
    print("📝 Тестовые аккаунты:")
    print("   admin     / AdminKorokNET  (администратор)")
    print("   operator  / operator123    (оператор)")
    print("   testuser  / qazqaz123      (пользователь)")
    print("")
    print("💡 ЛЮБОЙ логин и пароль тоже работают (для теста)!")
    print("=" * 60)
    app.run(debug=True, host='127.0.0.1', port=5000)