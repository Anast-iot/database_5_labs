from flask import Blueprint
from my_project.auth.controller.vending_machine_controller import VendingMachineController

vending_machine_bp = Blueprint('vending_machine_bp', __name__)
controller = VendingMachineController()

@vending_machine_bp.route('', methods=['GET'])
def get_all():
    return controller.get_all()

@vending_machine_bp.route('/<int:vm_id>', methods=['GET'])
def get_by_id(vm_id):
    return controller.get_by_id(vm_id)

@vending_machine_bp.route('', methods=['POST'])
def create():
    return controller.create()

@vending_machine_bp.route('/<int:vm_id>', methods=['PUT'])
def update(vm_id):
    return controller.update(vm_id)

@vending_machine_bp.route('/<int:vm_id>', methods=['DELETE'])
def delete(vm_id):
    return controller.delete(vm_id)

# Вимога п. 6: вивід даних зі стикувальної таблиці зв'язку M:M
@vending_machine_bp.route('/<int:vm_id>/products', methods=['GET'])
def get_products(vm_id):
    return controller.get_products(vm_id)