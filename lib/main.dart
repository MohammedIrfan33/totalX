import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:totalx/core/constants/app_strings.dart';
import 'package:totalx/core/routes/app_router.dart';
import 'package:totalx/core/services/image_picker_service.dart';
import 'package:totalx/core/services/location_service.dart';
import 'package:totalx/core/services/msg91_auth_service.dart';
import 'package:totalx/data/repositories/user_repository.dart';
import 'package:totalx/view_models/auth_view_model.dart';
import 'package:totalx/view_models/user_view_model.dart';

Future<void> main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  final authViewModel = AuthViewModel(Msg91AuthService());
  await authViewModel.checkSession();
  FlutterNativeSplash.remove();
  runApp(MyApp(authViewModel: authViewModel));
}

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.authService,
    this.userRepository,
    this.locationService,
    this.imagePickerService,
    this.authViewModel,
  });

  final Msg91AuthService? authService;
  final UserRepository? userRepository;
  final LocationService? locationService;
  final ImagePickerService? imagePickerService;
  final AuthViewModel? authViewModel;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AuthViewModel _authViewModel;
  late final bool _ownsAuthViewModel;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _ownsAuthViewModel = widget.authViewModel == null;
    _authViewModel =
        widget.authViewModel ?? AuthViewModel(widget.authService ?? Msg91AuthService());
    _router = createAppRouter(_authViewModel);
  }

  @override
  void dispose() {
    _router.dispose();
    if (_ownsAuthViewModel) {
      _authViewModel.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _authViewModel),
        ChangeNotifierProvider(
          create: (_) => UserViewModel(
            widget.userRepository ?? UserRepository(),
            locationService: widget.locationService,
            imagePickerService: widget.imagePickerService,
          ),
        ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(411.43, 911.24),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return MaterialApp.router(
            title: AppStrings.appName,
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              fontFamily: 'Montserrat',
              useMaterial3: true,
            ),
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
