import 'package:argiot/src/app/modules/auth/model/walkthrough_model.dart';

class WalkthroughRepository {
  // Local data for now since it's static content
  List<WalkthroughModel> getLocalWalkthroughData() => [
    WalkthroughModel(
      title: 'Land Management',
      description: 'Manage your farms and crops in one place. Add farm details and keep track of your farming activities.',
      imagePath: 'assets/image/land_management.png',
    ),
    WalkthroughModel(
      title: 'Schedule',
      description: 'Plan and organize your farming activities by keeping track of scheduled tasks and important dates.',
      imagePath: 'assets/image/schedule.png',
    ),
    WalkthroughModel(
      title: 'Cost Management',
      description: 'Track your farming expenses and monitor the costs associated with your farm activities.',
      imagePath: 'assets/image/man_power.png',
    ),
  ];
}
