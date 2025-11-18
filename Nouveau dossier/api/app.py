from flask import Flask, jsonify, request

app = Flask(__name__)

# بيانات وهمية للمياه
water_types = [
    {"id": 1, "name": "مياه معدنية"},
    {"id": 2, "name": "مياه صحراوية"},
    {"id": 3, "name": "مياه نقية"},
]

orders = []

@app.route('/water_types', methods=['GET'])
def get_water_types():
    return jsonify(water_types)

@app.route('/order', methods=['POST'])
def place_order():
    data = request.json
    if not data or not all(k in data for k in ("name", "phone", "address", "water_id", "quantity")):
        return jsonify({"error": "بيانات ناقصة"}), 400
    
    order = {
        "id": len(orders) + 1,
        "name": data['name'],
        "phone": data['phone'],
        "address": data['address'],
        "water_id": data['water_id'],
        "quantity": data['quantity'],
        "status": "تم استلام الطلب"
    }
    orders.append(order)
    return jsonify(order), 201

@app.route('/order/<int:order_id>', methods=['GET'])
def get_order_status(order_id):
    for order in orders:
        if order["id"] == order_id:
            return jsonify(order)
    return jsonify({"error": "طلب غير موجود"}), 404

if __name__ == '__main__':
    app.run(debug=True)