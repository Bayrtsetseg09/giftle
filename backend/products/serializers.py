from rest_framework import serializers
from .models import BudgetRange, Category, Occasion, Product


class CategorySerializer(serializers.ModelSerializer):
    product_count = serializers.IntegerField(read_only=True, default=0)

    class Meta:
        model = Category
        fields = ["id", "name", "slug", "product_count"]


class OccasionSerializer(serializers.ModelSerializer):
    class Meta:
        model = Occasion
        fields = ["id", "name", "slug"]


class BudgetRangeSerializer(serializers.ModelSerializer):
    class Meta:
        model = BudgetRange
        fields = ["id", "name", "min_price", "max_price"]


class ProductSerializer(serializers.ModelSerializer):
    category_name = serializers.CharField(source="category.name", read_only=True)
    occasion_name = serializers.CharField(source="occasion.name", read_only=True, allow_null=True)
    budget_range_name = serializers.CharField(source="budget_range.name", read_only=True, allow_null=True)

    class Meta:
        model = Product
        fields = [
            "id",
            "category",
            "category_name",
            "occasion",
            "occasion_name",
            "budget_range",
            "budget_range_name",
            "name",
            "description",
            "price",
            "image_url",
            "recipient",
            "is_monita",
            "is_box",
            "is_gift_item",
            "stock",
        ]
