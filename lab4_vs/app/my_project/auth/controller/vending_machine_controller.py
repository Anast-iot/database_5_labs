from flask import jsonify, request
from my_project.auth.service.vending_machine_service import VendingMachineService

class VendingMachineController:
    def __init__(self):
        self.service = VendingMachineService()

    def get_all(self):
        return jsonify(self.service.get_all()), 200

    def get_by_id(self, vm_id):
        data = self.service.get_by_id(vm_id)
        if not data:
            return jsonify({'error': 'Vending machine not found'}), 404
        return jsonify(data), 200

    def create(self):
        body = request.get_json()
        result = self.service.create(body)
        return jsonify(result), 201

    def update(self, vm_id):
        body = request.get_json()
        result = self.service.update(vm_id, body)
        if not result:
            return jsonify({'error': 'Vending machine not found'}), 404
        return jsonify(result), 200

    def delete(self, vm_id):
        success = self.service.delete(vm_id)
        if not success:
            return jsonify({'error': 'Vending machine not found'}), 404
        return jsonify({'message': 'Vending machine deleted successfully'}), 200

    def get_products(self, vm_id):
        data = self.service.get_products_in_vending_machine(vm_id)
        return jsonify(data), 200