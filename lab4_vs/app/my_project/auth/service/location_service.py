from my_project.auth.dao.location_dao import LocationDAO
from my_project.auth.dao.vending_machine_dao import VendingMachineDAO
from my_project.auth.domain.location import Location

class LocationService:
    def __init__(self):
        self.location_dao = LocationDAO()
        self.vm_dao = VendingMachineDAO()

    def get_all(self):
        return [loc.put_into_dto() for loc in self.location_dao.get_all()]

    def get_by_id(self, location_id):
        loc = self.location_dao.get_by_id(location_id)
        return loc.put_into_dto() if loc else None

    def create(self, data):
        new_loc = Location(
            city=data['city'],
            address=data['address'],
            gps_latitude=data['gps_latitude'],
            gps_longitude=data['gps_longitude'],
            place_description=data.get('place_description')
        )
        created = self.location_dao.create(new_loc)
        return created.put_into_dto()

    def update(self, location_id, data):
        updated = self.location_dao.update(location_id, data)
        return updated.put_into_dto() if updated else None

    def delete(self, location_id):
        return self.location_dao.delete(location_id)

    # Вимога пункту 6: вивід даних зі сторони зв'язку M:1 (автомати для локації)
    def get_vending_machines_for_location(self, location_id):
        machines = self.vm_dao.get_by_location_id(location_id)
        return [m.put_into_dto() for m in machines]