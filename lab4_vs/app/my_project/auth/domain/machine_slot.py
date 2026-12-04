from my_project import db
from my_project.auth.domain.product import Product

class MachineSlot(db.Model):
    __tablename__ = 'machine_slots'

    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    slot_code = db.Column(db.String(10), nullable=False)
    current_quantity = db.Column(db.Integer, nullable=False, default=0)
    max_capacity = db.Column(db.Integer, nullable=False, default=20)
    price = db.Column(db.Numeric(8, 2), nullable=False)
    vending_machines_id = db.Column(db.Integer, db.ForeignKey('vending_machines.id'), nullable=False)
    products_id = db.Column(db.Integer, db.ForeignKey('products.id'), nullable=False)

    product = db.relationship(Product, backref='slots', lazy=True)

    def put_into_dto(self):
        return {
            'id': self.id,
            'slot_code': self.slot_code,
            'current_quantity': self.current_quantity,
            'max_capacity': self.max_capacity,
            'price': float(self.price) if self.price else None,
            'vending_machines_id': self.vending_machines_id,
            'products_id': self.products_id
        }