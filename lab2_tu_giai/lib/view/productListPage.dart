import 'package:flutter/material.dart';
import 'package:screen1/model/product.dart';
import 'package:screen1/view/productCart.dart';

class ProductListPage extends StatelessWidget {
  final List<Product> products = [
    Product(
      imageUrl: 'assets/images/sanpham.jpg',
      title: 'Ví nam mini đơn thẻ VS22 chất da Saffiano...',
      price: 255000,
      rating: 4.5,
      views: 2100,
    ),
    Product(
      imageUrl: 'assets/images/sanpham.jpg',
      title: 'Túi đeo chéo LEACAT polyester chống thấm...',
      price: 315000,
      rating: 4.0,
      views: 1300,
    ),
    Product(
      imageUrl: 'assets/images/sanpham.jpg',
      title: 'Túi đeo chéo LEACAT polyester chống thấm...',
      price: 315000,
      rating: 4.0,
      views: 1300,
    ),
    Product(
      imageUrl: 'assets/images/sanpham.jpg',
      title: 'Túi đeo chéo LEACAT polyester chống thấm...',
      price: 315000,
      rating: 4.0,
      views: 1300,
    ),
    Product(
      imageUrl: 'assets/images/sanpham.jpg',
      title: 'Túi đeo chéo LEACAT polyester chống thấm...',
      price: 315000,
      rating: 4.0,
      views: 1300,
    ),
    Product(
      imageUrl: 'assets/images/sanpham.jpg',
      title: 'Túi đeo chéo LEACAT polyester chống thấm...',
      price: 315000,
      rating: 4.0,
      views: 1300,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            'Danh sách sản phẩm',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold
            ),
          ),
        ),
        backgroundColor: Colors.blue,

      ),
      body: GridView.builder(
        padding: EdgeInsets.all(8),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, // 2 cột
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 0.7, // tỉ lệ khung cho item
        ),
        itemCount: products.length,
        itemBuilder: (context, index) => ProductCard(product: products[index]),
      ),
    );
  }
}
