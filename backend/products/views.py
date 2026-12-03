from django.db.models import Count, Q
from rest_framework import generics
from rest_framework.exceptions import ValidationError
from .models import BudgetRange, Category, Occasion, Product
from .serializers import (
    BudgetRangeSerializer, CategorySerializer, OccasionSerializer, ProductSerializer,
)


class CategoryListView(generics.ListAPIView):
    queryset = Category.objects.annotate(product_count=Count("products")).order_by("id")
    serializer_class = CategorySerializer


class OccasionListView(generics.ListAPIView):
    queryset = Occasion.objects.all().order_by("name")
    serializer_class = OccasionSerializer


class BudgetRangeListView(generics.ListAPIView):
    queryset = BudgetRange.objects.all().order_by("min_price")
    serializer_class = BudgetRangeSerializer


class ProductListView(generics.ListAPIView):
    serializer_class = ProductSerializer

    def get_queryset(self):
        qs = Product.objects.select_related("category", "occasion", "budget_range").all()
        search = self.request.query_params.get("search", "").strip()
        name = self.request.query_params.get("name", "").strip()
        category = self.request.query_params.get("category")
        recipient = self.request.query_params.get("recipient")
        monita = self.request.query_params.get("monita")
        max_price = self.request.query_params.get("max_price")
        min_price = self.request.query_params.get("min_price")
        product_type = self.request.query_params.get("type")
        occasion = self.request.query_params.get("occasion")
        budget_range = self.request.query_params.get("budget_range")

        if search:
            qs = qs.filter(
                Q(name__icontains=search)
                | Q(description__icontains=search)
                | Q(category__name__icontains=search)
                | Q(recipient__icontains=search)
            )
        if name:
            qs = qs.filter(name__icontains=name)

        if category:
            qs = (
                qs.filter(category_id=category)
                if category.isdigit()
                else qs.filter(
                    Q(category__slug=category) | Q(category__name__icontains=category)
                )
            )
        if recipient:
            qs = qs.filter(recipient=recipient)
        if monita == "true":
            qs = qs.filter(is_monita=True)
        if product_type == "box":
            qs = qs.filter(is_box=True)
        elif product_type == "item":
            qs = qs.filter(is_gift_item=True)
        if occasion:
            qs = qs.filter(occasion_id=occasion) if occasion.isdigit() else qs.filter(occasion__name__icontains=occasion)
        if budget_range:
            qs = qs.filter(budget_range_id=budget_range)
        try:
            if min_price:
                qs = qs.filter(price__gte=int(min_price))
            if max_price:
                qs = qs.filter(price__lte=int(max_price))
        except ValueError as exc:
            raise ValidationError({"price": "Үнийн доод/дээд хязгаар тоо байх ёстой."}) from exc
        return qs.order_by("name")
