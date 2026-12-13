SELECT 'product', COUNT(*) FROM product
UNION ALL SELECT 'cafe_order', COUNT(*) FROM cafe_order
UNION ALL SELECT 'order_item', COUNT(*) FROM order_item
UNION ALL SELECT 'quantity', COALESCE(SUM(quantity),0) FROM order_item
UNION ALL SELECT 'total_cents', COALESCE(SUM(i.quantity*p.price_cents),0)
FROM order_item i JOIN product p ON p.id=i.product_id
ORDER BY 1;
