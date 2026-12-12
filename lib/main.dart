// ignore: deprecated_member_use
import 'dart:io';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'screens/agenda_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/patients_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/treatments_screen.dart';
import 'data/sqlite_odentis_repository.dart';
import 'state/odentis_controller.dart';
import 'theme/odentis_colors.dart';
import 'theme/odentis_theme.dart';
import 'widgets/odentis_modals.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  final controller = OdentisController(
    repository: SqliteOdentisRepository(),
  );
  await controller.initialize();
  runApp(OdentisApp(controller: controller));
}

class OdentisApp extends StatefulWidget {
  const OdentisApp({super.key, this.controller});

  final OdentisController? controller;

  @override
  State<OdentisApp> createState() => _OdentisAppState();
}

class _OdentisAppState extends State<OdentisApp> {
  late final OdentisController _controller;
  late final Future<void>? _initialization;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    final controller = widget.controller;
    if (controller == null) {
      _controller = OdentisController(
        repository: SqliteOdentisRepository(),
      );
      _initialization = _controller.initialize();
    } else {
      _controller = controller;
      _initialization = null;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openNewAppointment(BuildContext context) async {
    await showNewAppointmentSheet(
      context: context,
      patients: _controller.patients,
      treatments: _controller.treatments,
      onCreate: ({
        required String patientId,
        required String treatmentTitle,
        required String dateLabel,
        required String timeLabel,
        required int durationMinutes,
        required String notes,
      }) {
        return _controller.addAppointment(
          patientId: patientId,
          treatmentTitle: treatmentTitle,
          dateLabel: dateLabel,
          timeLabel: timeLabel,
          durationMinutes: durationMinutes,
          notes: notes,
        );
      },
    );
  }

  Future<void> _openNewPatient(BuildContext context) async {
    await showNewPatientSheet(
      context: context,
      onCreate: ({
        required String fullName,
        required int age,
        required String phone,
        required String email,
        required String allergies,
        required String clinicalNotes,
      }) {
        return _controller.addPatient(
          fullName: fullName,
          age: age,
          phone: phone,
          email: email,
          allergies: allergies,
          clinicalNotes: clinicalNotes,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Odentis',
      debugShowCheckedModeBanner: false,
      theme: buildOdentisTheme(),
      home: Builder(
        builder: (context) {
          final initialization = _initialization;
          if (initialization == null) return _buildHome(context);
          return FutureBuilder<void>(
            future: initialization,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Scaffold(
                  body: Center(
                    child:
                        Text('No se pudo iniciar Odentis: ${snapshot.error}'),
                  ),
                );
              }
              if (snapshot.connectionState != ConnectionState.done) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              return _buildHome(context);
            },
          );
        },
      ),
    );
  }

  Widget _buildHome(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final screens = [
          DashboardScreen(
            controller: _controller,
            onNewAppointmentTap: () => _openNewAppointment(context),
            onNavigateToAgenda: () => setState(() => _selectedIndex = 1),
            onNavigateToTreatments: () => setState(() => _selectedIndex = 3),
          ),
          AgendaScreen(
            controller: _controller,
            onNewAppointmentTap: () => _openNewAppointment(context),
          ),
          PatientsScreen(
            controller: _controller,
            onNewPatientTap: () => _openNewPatient(context),
          ),
          TreatmentsScreen(
            controller: _controller,
            onBookTreatmentTap: () => _openNewAppointment(context),
          ),
          ProfileScreen(controller: _controller),
        ];

        return Scaffold(
          backgroundColor: OdentisColors.porcelainBackground,
          body: SafeArea(
            child: IndexedStack(
              index: _selectedIndex,
              children: screens,
            ),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            backgroundColor: OdentisColors.pureWhiteSurface,
            elevation: 0,
            indicatorColor: OdentisColors.tealContainer,
            onDestinationSelected: (index) =>
                setState(() => _selectedIndex = index),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon:
                    Icon(Icons.home_rounded, color: OdentisColors.tealPrimary),
                label: 'Inicio',
              ),
              NavigationDestination(
                icon: Icon(Icons.calendar_month_outlined),
                selectedIcon: Icon(
                  Icons.calendar_month_rounded,
                  color: OdentisColors.tealPrimary,
                ),
                label: 'Agenda',
              ),
              NavigationDestination(
                icon: Icon(Icons.people_outline),
                selectedIcon: Icon(
                  Icons.people_rounded,
                  color: OdentisColors.tealPrimary,
                ),
                label: 'Pacientes',
              ),
              NavigationDestination(
                icon: Icon(Icons.medical_services_outlined),
                selectedIcon: Icon(
                  Icons.medical_services_rounded,
                  color: OdentisColors.tealPrimary,
                ),
                label: 'Servicios',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(
                  Icons.person_rounded,
                  color: OdentisColors.tealPrimary,
                ),
                label: 'Perfil',
              ),
            ],
          ),
        );
      },
    );
  }
}
