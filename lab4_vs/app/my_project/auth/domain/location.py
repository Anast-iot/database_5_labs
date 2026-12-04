from my_project import db

class Location(db.Model):
    __tablename__ = 'locations'

    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    city = db.Column(db.String(50), nullable=False)
    address = db.Column(db.String(150), nullable=False)
    gps_latitude = db.Column(db.Numeric(9, 6), nullable=False)
    gps_longitude = db.Column(db.Numeric(9, 6), nullable=False)
    place_description = db.Column(db.String(225), nullable=True)

    vending_machines = db.relationship('VendingMachine', backref='location', lazy=True, cascade="all, delete-orphan")
    
    def put_into_dto(self):
        return {
            'id': self.id,
            'city': self.city,
            'address': self.address,
            'gps_latitude': float(self.gps_latitude) if self.gps_latitude else None,
            'gps_longitude': float(self.gps_longitude) if self.gps_longitude else None,
            'place_description': self.place_description
        }