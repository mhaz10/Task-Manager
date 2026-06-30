import 'package:go_router/go_router.dart';
import 'package:task_manager/features/auth/views/login_view.dart';
import 'package:task_manager/features/auth/views/register_view.dart';
import 'package:task_manager/features/home/data/model/project_model.dart';
import 'package:task_manager/features/home/views/home_view.dart';
import '../../features/home/views/project_details_screen.dart';
import '../cache/cache_data.dart';

abstract class AppRouter {
  static const String kLogin = '/';
  static const String kRegister = '/register';
  static const String kHome = '/home';
  static const String kProjectDetails = '/project-details';


  static final router = GoRouter(
    initialLocation: CacheData.accessToken != null
        ? AppRouter.kHome
        : AppRouter.kLogin,
    routes: [
      GoRoute(
        path: kLogin,
        builder: (context, state) => const LoginView(),
      ),
      GoRoute(
        path: kRegister,
        builder: (context, state) => const RegisterView(),
      ),
      GoRoute(
        path: kHome,
        builder: (context, state) => const HomeView(),
      ),
      GoRoute(
        path: kProjectDetails,
        builder: (context, state) => ProjectDetailsView(project: state.extra as ProjectModel,),
      ),
    ],
  );
}