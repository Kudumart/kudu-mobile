import 'package:kudu/core/design_system/design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/search_filter.dart';
import '../../providers/home_provider.dart';
import '../../providers/profile_provider.dart';
import 'customers_orders.dart';
import 'orders.dart';

class OrderMainScreen extends StatefulWidget {
  final SearchFilter? searchFilter;
  const OrderMainScreen({this.searchFilter, super.key});

  @override
  State<OrderMainScreen> createState() => _OrderMainScreenState();
}

class _OrderMainScreenState extends State<OrderMainScreen> with TickerProviderStateMixin{
  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    var provider = Provider.of<ProfileViewModel>(context, listen: false);

    return PopScope(
      onPopInvokedWithResult: (c,result){
        Provider.of<HomeViewModel>(context, listen: false).searchValue = "";
      },
      child: GestureDetector(
        onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
        child: Scaffold(
        backgroundColor: KuduColors.cream,
          appBar: KuduAppBar(
        title: "Orders",
        subtitle: provider.accountType == 'Vendor'
            ? "Purchases and sales in one place"
            : "Track your purchases",
        onBack: (){
                Navigator.of(context).pop();
                Provider.of<HomeViewModel>(context, listen: false).searchValue = "";
              },
      ),
          body: Column(
            children: [
              if (provider.accountType == 'Vendor')
                KuduTabBar(
                  controller: _tabController,
                  tabs: const ["My orders", "Customer orders"],
                ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    OrderScreen(searchFilter: widget.searchFilter),
                    CustomersOrdersScreen(searchFilter: widget.searchFilter),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
