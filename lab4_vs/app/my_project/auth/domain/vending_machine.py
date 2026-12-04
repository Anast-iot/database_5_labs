from my_project import db
from my_project.auth.domain.machine_slot import MachineSlot

class VendingMachine(db.Model):
    __tablename__ = 'vending_machines'

    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    serial_number = db.Column(db.String(50), unique=True, nullable=False)
    model = db.Column(db.String(100), nullable=False)
    installation_date = db.Column(db.Date, nullable=False)
    status = db.Column(db.String(20), nullable=False, default='active')
    locations_id = db.Column(db.Integer, db.ForeignKey('locations.id'), nullable=False)

    slots = db.relationship(MachineSlot, backref='vending_machine', lazy=True, cascade="all, delete-orphan")

    def put_into_dto(self):
        return {
            'id': self.id,
            'serial_number': self.serial_number,
            'model': self.model,
            'installation_date': self.installation_date.isoformat() if self.installation_date else None,
            'status': self.status,
            'locations_id': self.locations_id
        }