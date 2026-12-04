import os
import yaml
from flask import Flask
from flask_sqlalchemy import SQLAlchemy

db = SQLAlchemy()

def create_app():
    app = Flask(__name__)

    # Читання налаштувань підключення з app.yml
    config_path = os.path.join(os.path.dirname(__file__), '../config/app.yml')
    with open(config_path, 'r', encoding='utf-8') as f:
        config = yaml.safe_load(f)['db']

    app.config['SQLALCHEMY_DATABASE_URI'] = (
        f"mysql+pymysql://{config['user']}:{config['password']}@"
        f"{config['host']}:{config['port']}/{config['database']}?charset=utf8mb4"
    )
    app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False

    db.init_app(app)

    # Реєстрація маршрутів
    from my_project.auth.route.location_route import location_bp
    from my_project.auth.route.vending_machine_route import vending_machine_bp
    from my_project.auth.route.stored_procedure_route import procedure_bp

    app.register_blueprint(location_bp, url_prefix='/api/locations')
    app.register_blueprint(vending_machine_bp, url_prefix='/api/vending-machines')
    app.register_blueprint(procedure_bp, url_prefix='/api/procedures')

    return app