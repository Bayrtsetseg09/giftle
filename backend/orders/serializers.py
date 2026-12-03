from rest_framework import serializers
from .models import Order, OrderItem


class OrderItemSerializer(serializers.ModelSerializer):
    class Meta:
        model = OrderItem
        fields = ["id", "product", "gift_box", "title", "unit_price", "quantity"]


class OrderSerializer(serializers.ModelSerializer):
    items = OrderItemSerializer(many=True)

    class Meta:
        model = Order
        fields = ["id", "phone", "address", "total_amount", "status", "created_at", "items"]
        read_only_fields = ["id", "status", "created_at", "total_amount"]

    def validate_items(self, value):
        if not value:
            raise serializers.ValidationError("Захиалгад дор хаяж нэг бараа байна.")
        return value

    def create(self, validated_data):
        items_data = validated_data.pop("items", [])
        total = sum(item["unit_price"] * item.get("quantity", 1) for item in items_data)
        order = Order.objects.create(total_amount=total, **validated_data)
        for item_data in items_data:
            OrderItem.objects.create(order=order, **item_data)
        return order
