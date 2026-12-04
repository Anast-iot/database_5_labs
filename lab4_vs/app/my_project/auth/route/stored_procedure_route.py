from flask import Blueprint, jsonify, request, make_response
from my_project.auth.controller.stored_procedure_controller import StoredProcedureController

procedure_bp = Blueprint('procedure_bp', __name__)
controller = StoredProcedureController()

# 1. Параметризована вставка
@procedure_bp.route('/insert-location', methods=['POST'])
def call_insert_location():
    data = request.get_json()
    result = controller.insert_location(data)
    return make_response(jsonify(result), 201)

# 2. Вставка зв'язку M:M за назвами
@procedure_bp.route('/link-product', methods=['POST'])
def call_link_product():
    data = request.get_json()
    result = controller.add_product_by_names(data)
    return make_response(jsonify(result), 201)

# 3. Пакетна вставка 10 рядків
@procedure_bp.route('/batch-insert', methods=['POST'])
def call_batch_insert():
    result = controller.batch_insert_noname()
    return make_response(jsonify(result), 201)

# 4. Процедура з функцією AVG
@procedure_bp.route('/machine-summary/<int:m_id>', methods=['GET'])
def call_machine_summary(m_id):
    result = controller.get_machine_summary(m_id)
    if result:
        return make_response(jsonify(result), 200)
    return make_response(jsonify({"error": "Not found"}), 404)

# 5. Процедура з курсором
@procedure_bp.route('/split-products', methods=['POST'])
def call_split_products():
    result = controller.split_products()
    return make_response(jsonify(result), 200)

