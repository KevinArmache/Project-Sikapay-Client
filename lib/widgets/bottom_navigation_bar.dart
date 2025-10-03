import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';

class GFBottomNavBar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTabChanged;

  const GFBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTabChanged,
  });

  @override
  // ignore: library_private_types_in_public_api
  _GFBottomNavBarState createState() => _GFBottomNavBarState();
}

class _GFBottomNavBarState extends State<GFBottomNavBar>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(_handleTabSelection);
  }

  void _handleTabSelection() {
    if (tabController.indexIsChanging) {
      widget.onTabChanged(tabController.index);
    }
  }

  @override
  void didUpdateWidget(GFBottomNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentIndex != tabController.index) {
      tabController.animateTo(widget.currentIndex);
    }
  }

  @override
  void dispose() {
    tabController.removeListener(_handleTabSelection);
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GFTabBar(
      length: 2,
      controller: tabController,
      tabBarHeight: 60,
      tabBarColor: GFColors.DARK,
      labelColor: GFColors.SUCCESS,
      unselectedLabelColor: GFColors.WHITE,
      indicatorColor: Colors.transparent,
      tabs: [
        Tab(
          icon: Icon(Icons.home),
          child: Text("Dashboard", style: TextStyle(fontSize: 12)),
        ),
        Tab(
          icon: Icon(Icons.history),
          child: Text("Historique", style: TextStyle(fontSize: 12)),
        ),
      ],
    );
  }
}
