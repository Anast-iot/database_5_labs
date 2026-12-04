from my_project import db

class Product(db.Model):
    __tablename__ = 'products'

    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    product_name = db.Column(db.String(150), nullable=False)
    barcode = db.Column(db.String(50), unique=True, nullable=False)
    weight_grams = db.Column(db.Integer, nullable=False)
    price_base = db.Column(db.Numeric(8, 2), nullable=False)
    brands_id = db.Column(db.Integer, nullable=False)
    categories_id = db.Column(db.Integer, nullable=False)

    def put_into_dto(self):
        return {
            'id': self.id,
            'product_name': self.product_name,
            'barcode': self.barcode,
            'weight_grams': self.weight_grams,
            'price_base': float(self.price_base) if self.price_base else None,
            'brands_id': self.brands_id,
            'categories_id': self.categories_id
        }