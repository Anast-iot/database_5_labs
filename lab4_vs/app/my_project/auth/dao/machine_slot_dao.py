from my_project.auth.domain.machine_slot import MachineSlot

class MachineSlotDAO:
    def get_slots_by_vending_machine(self, vm_id):
        return MachineSlot.query.filter_by(vending_machines_id=vm_id).all()