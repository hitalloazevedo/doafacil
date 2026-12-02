import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/admin_ongs_bloc.dart';
import 'bloc/auth_bloc.dart';
import 'bloc/donor_donations_bloc.dart';
import 'bloc/my_ong_bloc.dart';
import 'bloc/ong_received_bloc.dart';
import 'bloc/ongs_bloc.dart';
import 'core/data_providers/auth_data_provider.dart';
import 'core/data_providers/donation_data_provider.dart';
import 'core/data_providers/ong_data_provider.dart';
import 'core/theme/app_input_theme.dart';
import 'login_page.dart';
import 'navigation/app_shell.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({
    super.key,
    this.authDataProvider,
    this.ongDataProvider,
    this.donationDataProvider,
  });

  final AuthDataProvider? authDataProvider;
  final OngDataProvider? ongDataProvider;
  final DonationDataProvider? donationDataProvider;

  @override
  Widget build(BuildContext context) {
    final authProvider = authDataProvider ?? AuthDataProvider();
    final ongProvider = ongDataProvider ?? OngDataProvider();
    final donationProvider = donationDataProvider ?? DonationDataProvider();

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              AuthBloc(authDataProvider: authProvider)
                ..add(const AuthSessionRestored()),
        ),
        BlocProvider(
          create: (_) =>
              OngsBloc(ongDataProvider: ongProvider)
                ..add(const OngsLoadRequested()),
        ),
        BlocProvider(
          create: (_) =>
              DonorDonationsBloc(donationDataProvider: donationProvider),
        ),
        BlocProvider(create: (_) => MyOngBloc(ongDataProvider: ongProvider)),
        BlocProvider(
          create: (_) =>
              OngReceivedBloc(donationDataProvider: donationProvider),
        ),
        BlocProvider(
          create: (_) => AdminOngsBloc(ongDataProvider: ongProvider),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'DoaFácil',
        theme: ThemeData(inputDecorationTheme: AppInputTheme.decorationTheme),
        initialRoute: '/home',
        onGenerateInitialRoutes: (_) => [
          MaterialPageRoute(builder: (_) => const AppShell()),
        ],
        routes: {
          '/': (context) => const LoginPage(),
          '/home': (context) => const AppShell(),
        },
      ),
    );
  }
}
