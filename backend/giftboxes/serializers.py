from rest_framework import serializers
from .models import CustomGiftBox


class CustomGiftBoxSerializer(serializers.ModelSerializer):
    class Meta:
        model = CustomGiftBox
        fields = [
            "id",
            "recipient",
            "budget",
            "box",
            "items",
            "greeting_message",
            "open_when_notes",
            "total_price",
            "created_at",
        ]
        read_only_fields = ["id", "total_price", "created_at"]

    def create(self, validated_data):
        items = validated_data.pop("items", [])
        gift_box = CustomGiftBox.objects.create(**validated_data)
        gift_box.items.set(items)
        box_price = gift_box.box.price if gift_box.box else 0
        gift_box.total_price = box_price + sum(item.price for item in items)
        gift_box.save(update_fields=["total_price"])
        return gift_box
