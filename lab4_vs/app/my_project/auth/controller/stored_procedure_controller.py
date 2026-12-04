from my_project import db
from sqlalchemy import text

class StoredProcedureController:
    # 1. Виклик процедури параметризованої вставки локації
    def insert_location(self, data):
        query = text("""
            CALL sp_insert_location(:city, :address, :lat, :lon, :description)
        """)
        db.session.execute(query, {
            'city': data.get('city'),
            'address': data.get('address'),
            'lat': data.get('gps_latitude'),
            'lon': data.get('gps_longitude'),
            'description': data.get('place_description')
        })
        db.session.commit()
        return {"message": "Location inserted successfully via Stored Procedure!"}

    # 2. Виклик процедури зв'язку M:M за назвами
    def add_product_by_names(self, data):
        query = text("""
            CALL sp_add_product_to_machine_by_names(:model, :product, :slot, :price)
        """)
        db.session.execute(query, {
            'model': data.get('model'),
            'product': data.get('product_name'),
            'slot': data.get('slot_code'),
            'price': data.get('price')
        })
        db.session.commit()
        return {"message": "Product linked to Vending Machine successfully via Stored Procedure!"}

    # 3. Виклик пакетної вставки 10 категорій Noname
    def batch_insert_noname(self):
        query = text("CALL sp_insert_ten_noname_categories()")
        db.session.execute(query)
        db.session.commit()
        return {"message": "10 Noname categories created successfully!"}

    # 4. Виклик процедури, яка повертає середню ціну через функцію
    def get_machine_summary(self, machine_id):
        query = text("CALL sp_get_machine_summary_with_avg(:m_id)")
        result = db.session.execute(query, {'m_id': machine_id}).mappings().first()
        if result:
            return dict(result)
        return None

    # 5. Виклик процедури з курсором
    def split_products(self):
        query = text("CALL sp_split_products_with_cursor()")
        result = db.session.execute(query).mappings().first()
        db.session.commit()
        return dict(result) if result else {"message": "Done"}

    