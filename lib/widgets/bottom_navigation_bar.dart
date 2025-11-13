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
  State<GFBottomNavBar> createState() => _GFBottomNavBarState(); // type public
}

class _GFBottomNavBarState extends State<GFBottomNavBar>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 5, vsync: this);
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
      length: 5,
      controller: tabController,
      tabBarHeight: 60,
      tabBarColor: GFColors.TRANSPARENT,
      labelColor: GFColors.BLACK,
      unselectedLabelColor: GFColors.NEUTRAL,
      indicatorColor: Colors.transparent,
      tabs: [
        Tab(
          icon: Icon(Icons.space_dashboard_outlined),
          child: Text(
            "Accueil",
            style: TextStyle(fontSize: 9),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
        Tab(
          icon: Icon(Icons.history),
          child: Text(
            "Historique",
            style: TextStyle(fontSize: 9),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
        Tab(
          icon: Icon(Icons.webhook),
          child: Text(
            "Webhooks",
            style: TextStyle(fontSize: 9),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
        Tab(
          icon: Icon(Icons.sms_outlined),
          child: Text(
            "Messages",
            style: TextStyle(fontSize: 9),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
        Tab(
          icon: Icon(Icons.person_outline),
          child: Text(
            "Profil",
            style: TextStyle(fontSize: 9),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
