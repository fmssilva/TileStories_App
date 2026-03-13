import 'package:flutter/foundation.dart' show kDebugMode;
import 'nav_item.dart';
import '../../utils/i18n/models/translatable_string.dart';
import '../../domains/home/pages/home_page.dart';
import '../../domains/panorama/pages/panorama_ar_page.dart';
import '../test/demo_pages/demo_nav1_page.dart';
import '../test/demo_pages/demo_nav1_child_a_page.dart';
import '../test/demo_pages/demo_nav1_child_b_page.dart';
import '../test/demo_pages/demo_nav1_child_c_page.dart';
import '../test/demo_pages/demo_nav2_page.dart';
import '../test/demo_pages/demo_nav3_page.dart';
import '../test/demo_pages/demo_nav4_page.dart';

final List<NavItem> _debugNavRoutes = [
  NavItem(
    id: 'demo-nav1',
    path: '/demo-nav1',
    label: const TranslatableString(pt: 'Demo Nav 1', en: 'Demo Nav 1'),
    labelShort: const TranslatableString(pt: 'Demo1', en: 'Demo1'),
    builder: (context) => const DemoNav1Page(),
    metadata: const NavMetadata(showInNav: true, requiresAuth: false, order: 5, showInBreadcrumb: true),
    children: [
      NavItem(id: 'demo-nav1-child-a', path: '/demo-nav1/child-a', label: const TranslatableString(pt: 'Child A', en: 'Child A'), builder: (context) => const DemoNav1ChildAPage(), metadata: const NavMetadata(showInNav: true, requiresAuth: false, order: 51, showInBreadcrumb: true)),
      NavItem(id: 'demo-nav1-child-b', path: '/demo-nav1/child-b', label: const TranslatableString(pt: 'Child B', en: 'Child B'), builder: (context) => const DemoNav1ChildBPage(), metadata: const NavMetadata(showInNav: true, requiresAuth: false, order: 52, showInBreadcrumb: true)),
      NavItem(id: 'demo-nav1-child-c', path: '/demo-nav1/child-c', label: const TranslatableString(pt: 'Child C', en: 'Child C'), builder: (context) => const DemoNav1ChildCPage(), metadata: const NavMetadata(showInNav: true, requiresAuth: false, order: 53, showInBreadcrumb: true)),
    ],
  ),
  NavItem(id: 'demo-nav2', path: '/demo-nav2', label: const TranslatableString(pt: 'Demo Nav 2', en: 'Demo Nav 2'), labelShort: const TranslatableString(pt: 'Demo2', en: 'Demo2'), builder: (context) => const DemoNav2Page(), metadata: const NavMetadata(showInNav: true, requiresAuth: false, order: 6, showInBreadcrumb: true)),
  NavItem(id: 'demo-nav3', path: '/demo-nav3', label: const TranslatableString(pt: 'Demo Nav 3', en: 'Demo Nav 3'), labelShort: const TranslatableString(pt: 'Demo3', en: 'Demo3'), builder: (context) => const DemoNav3Page(), metadata: const NavMetadata(showInNav: true, requiresAuth: false, order: 7, showInBreadcrumb: true)),
  NavItem(id: 'demo-nav4', path: '/demo-nav4', label: const TranslatableString(pt: 'Demo Nav 4', en: 'Demo Nav 4'), labelShort: const TranslatableString(pt: 'Demo4', en: 'Demo4'), builder: (context) => const DemoNav4Page(), metadata: const NavMetadata(showInNav: true, requiresAuth: false, order: 8, showInBreadcrumb: true)),
];

List<NavItem> get navigationConfig => [
  NavItem(id: 'home', path: '/', label: const TranslatableString(pt: 'Inicio', en: 'Home'), labelShort: const TranslatableString(pt: 'Inicio', en: 'Home'), builder: (context) => const HomePage(), metadata: const NavMetadata(showInNav: true, requiresAuth: false, order: 1, showInBreadcrumb: true)),
  NavItem(id: 'panorama', path: '/panorama', label: const TranslatableString(pt: 'Panorama', en: 'Panorama'), labelShort: const TranslatableString(pt: 'Panorama', en: 'Panorama'), builder: (context) => const PanoramaARPage(), metadata: const NavMetadata(showInNav: true, requiresAuth: false, order: 2, showInBreadcrumb: true)),
  if (kDebugMode) ..._debugNavRoutes,
];