from flask import jsonify, request
from my_project.auth.service.location_service import LocationService

class LocationController:
    def __init__(self):
        self.service = LocationService()

    def get_all(self):
        return jsonify(self.service.get_all()), 200

    def get_by_id(self, location_id):
        data = self.service.get_by_id(location_id)
        if not data:
            return jsonify({'error': 'Location not found'}), 404
        return jsonify(data), 200

    def create(self):
        body = request.get_json()
        result = self.service.create(body)
        return jsonify(result), 201

    def update(self, location_id):
        body = request.get_json()
        result = self.service.update(location_id, body)
        if not result:
            return jsonify({'error': 'Location not found'}), 404
        return jsonify(result), 200

    def delete(self, location_id):
        success = self.service.delete(location_id)
        if not success:
            return jsonify({'error': 'Location not found or cannot delete'}), 404
        return jsonify({'message': 'Location deleted successfully'}), 200

    def get_vending_machines(self, location_id):
        data = self.service.get_vending_machines_for_location(location_id)
        return jsonify(data), 200