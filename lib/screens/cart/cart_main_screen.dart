import 'package:flutter/material.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:provider/provider.dart';

import '../../models/search_filter.dart';
import '../../providers/home_provider.dart';
import 'cart.dart';

class CartMainScreen extends StatefulWidget {
  final SearchFilter? searchFilter;
  const CartMainScreen({this.searchFilter, super.key});

  @override
  State<CartMainScreen> createState() => _CartMainScreenState();
}

class _CartMainScreenState extends State<CartMainScreen> {
  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (c, result) {
        Provider.of<HomeViewModel>(context, listen: false).searchValue = "";
      },
      child: GestureDetector(
        onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
        child: Scaffold(
          backgroundColor: KuduColors.cream,
          appBar: KuduAppBar(
            title: "My cart",
            onBack: () {
              Provider.of<HomeViewModel>(context, listen: false).searchValue =
                  "";
              Navigator.of(context).pop();
            },
          ),
          body: CartScreen(
            searchFilter: widget.searchFilter,
            isInShell: false,
          ),
        ),
      ),
    );
  }
}
