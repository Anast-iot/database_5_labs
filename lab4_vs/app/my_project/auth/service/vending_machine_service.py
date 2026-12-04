from datetime import datetime
from my_project.auth.dao.vending_machine_dao import VendingMachineDAO
from my_project.auth.dao.machine_slot_dao import MachineSlotDAO
from my_project.auth.domain.vending_machine import VendingMachine

class VendingMachineService:
    def __init__(self):
        self.vm_dao = VendingMachineDAO()
        self.slot_dao = MachineSlotDAO()

    def get_all(self):
        return [vm.put_into_dto() for vm in self.vm_dao.get_all()]

    def get_by_id(self, vm_id):
        vm = self.vm_dao.get_by_id(vm_id)
        return vm.put_into_dto() if vm else None

    def create(self, data):
        new_vm = VendingMachine(
            serial_number=data['serial_number'],
            model=data['model'],
            installation_date=datetime.strptime(data['installation_date'], '%Y-%m-%d').date(),
            status=data.get('status', 'active'),
            locations_id=data['locations_id']
        )
        created = self.vm_dao.create(new_vm)
        return created.put_into_dto()

    def update(self, vm_id, data):
        updated = self.vm_dao.update(vm_id, data)
        return updated.put_into_dto() if updated else None

    def delete(self, vm_id):
        return self.vm_dao.delete(vm_id)

    # Вимога пункту 6: вивід даних зв'язку M:M через стикувальну таблицю machine_slots
    def get_products_in_vending_machine(self, vm_id):
        slots = self.slot_dao.get_slots_by_vending_machine(vm_id)
        products = []
        for slot in slots:
            if slot.product:
                p_dto = slot.product.put_into_dto()
                p_dto['slot_code'] = slot.slot_code
                p_dto['current_quantity'] = slot.current_quantity
                p_dto['slot_price'] = float(slot.price)
                products.append(p_dto)
        return products