import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/database/database_helper.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/home/bloc/home_bloc.dart';
import 'features/procedures/bloc/procedures_bloc.dart';
import 'features/settings/bloc/theme_bloc.dart';
import 'features/reports/bloc/reports_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'dart:io';

void main() {
  // Initialize FFI for Desktop (Windows/Linux) if needed
  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  runApp(const BostaApp());
}

class BostaApp extends StatelessWidget {
  const BostaApp({super.key});

  @override
  Widget build(BuildContext context) {
    // We create an instance of DatabaseHelper to pass to Blocs
    final dbHelper = DatabaseHelper.instance;

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => ThemeBloc()),
        BlocProvider(
          create: (context) =>
              ProceduresBloc(databaseHelper: dbHelper)..add(LoadProcedures()),
        ),
        BlocProvider(
          create: (context) =>
              HomeBloc(databaseHelper: dbHelper)..add(CheckDatabaseStatus()),
        ),
        BlocProvider(create: (context) => ReportsBloc()),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, state) {
          return MaterialApp.router(
            title: 'Bosta App',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: state.themeMode,
            routerConfig: appRouter,
            locale: const Locale('ar'), // Set default locale to Arabic
            builder: (context, child) {
              return Directionality(
                textDirection: TextDirection.rtl,
                child: child!,
              );
            },
          );
        },
      ),
    );
  }
}
