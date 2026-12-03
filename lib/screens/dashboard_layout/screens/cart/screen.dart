import 'package:flutter/material.dart';
import 'package:kudu/core/design_system/design_system.dart';

import '../../../cart/cart.dart';

class MyCartScreen extends StatefulWidget {
  const MyCartScreen({super.key});

  @override
  State<MyCartScreen> createState() => _MyCartScreenState();
}

class _MyCartScreenState extends State<MyCartScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KuduColors.cream,
      appBar: const KuduAppBar.root(
        title: 'Cart',
        eyebrow: 'Your bag',
      ),
      body: const CartScreen(isInShell: true),
    );
  }
}
