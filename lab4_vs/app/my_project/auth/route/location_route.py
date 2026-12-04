from flask import Blueprint
from my_project.auth.controller.location_controller import LocationController

location_bp = Blueprint('location_bp', __name__)
controller = LocationController()

@location_bp.route('', methods=['GET'])
def get_all():
    return controller.get_all()

@location_bp.route('/<int:location_id>', methods=['GET'])
def get_by_id(location_id):
    return controller.get_by_id(location_id)

@location_bp.route('', methods=['POST'])
def create():
    return controller.create()

@location_bp.route('/<int:location_id>', methods=['PUT'])
def update(location_id):
    return controller.update(location_id)

@location_bp.route('/<int:location_id>', methods=['DELETE'])
def delete(location_id):
    return controller.delete(location_id)

# Вимога п. 6: вивід даних зі сторони зв'язку M:1
@location_bp.route('/<int:location_id>/vending-machines', methods=['GET'])
def get_vending_machines(location_id):
    return controller.get_vending_machines(location_id)