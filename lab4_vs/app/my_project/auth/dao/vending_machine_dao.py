from datetime import datetime
from my_project import db
from my_project.auth.domain.vending_machine import VendingMachine

class VendingMachineDAO:
    def get_all(self):
        return VendingMachine.query.all()

    def get_by_id(self, vm_id):
        return VendingMachine.query.get(vm_id)

    def get_by_location_id(self, location_id):
        return VendingMachine.query.filter_by(locations_id=location_id).all()

    def create(self, vm):
        db.session.add(vm)
        db.session.commit()
        return vm

    def update(self, vm_id, data):
        vm = VendingMachine.query.get(vm_id)
        if vm:
            vm.serial_number = data.get('serial_number', vm.serial_number)
            vm.model = data.get('model', vm.model)
            if 'installation_date' in data:
                vm.installation_date = datetime.strptime(data['installation_date'], '%Y-%m-%d').date()
            vm.status = data.get('status', vm.status)
            vm.locations_id = data.get('locations_id', vm.locations_id)
            db.session.commit()
        return vm

    def delete(self, vm_id):
        vm = VendingMachine.query.get(vm_id)
        if vm:
            db.session.delete(vm)
            db.session.commit()
            return True
        return False