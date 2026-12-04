from my_project import db
from my_project.auth.domain.location import Location

class LocationDAO:
    def get_all(self):
        return Location.query.all()

    def get_by_id(self, location_id):
        return Location.query.get(location_id)

    def create(self, location):
        db.session.add(location)
        db.session.commit()
        return location

    def update(self, location_id, data):
        loc = Location.query.get(location_id)
        if loc:
            loc.city = data.get('city', loc.city)
            loc.address = data.get('address', loc.address)
            loc.gps_latitude = data.get('gps_latitude', loc.gps_latitude)
            loc.gps_longitude = data.get('gps_longitude', loc.gps_longitude)
            loc.place_description = data.get('place_description', loc.place_description)
            db.session.commit()
        return loc

    def delete(self, location_id):
        loc = Location.query.get(location_id)
        if loc:
            db.session.delete(loc)
            db.session.commit()
            return True
        return False