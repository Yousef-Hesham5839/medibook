import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/l10n/locale_cubit.dart';
import '../../../../core/services/notification_service.dart';
import '../../../appointments/presentation/screens/admin_panel_screen.dart';
import '../../../appointments/presentation/screens/my_appointments_screen.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../bloc/doctors_bloc.dart';
import '../bloc/doctors_event.dart';
import '../bloc/doctors_state.dart';
import 'doctor_details_screen.dart';

class DoctorsListScreen extends StatefulWidget {
  const DoctorsListScreen({super.key});

  @override
  State<DoctorsListScreen> createState() => _DoctorsListScreenState();
}

class _DoctorsListScreenState extends State<DoctorsListScreen> {
  final _searchController = TextEditingController();

  final List<String> specialties = [
    'All',
    'Cardiology',
    'Dermatology',
    'Dentistry',
    'Pediatrics',
  ];

  @override
  void initState() {
    super.initState();
    getIt<NotificationService>().initialize();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentLocale = Localizations.localeOf(context);

    final authState = context.watch<AuthBloc>().state;
    final isAdmin = (authState is Authenticated) && (authState.user.role == 'admin');

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appName),
        actions: [
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.admin_panel_settings),
              tooltip: l10n.admin,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminPanelScreen()),
                );
              },
            ),
          if (!isAdmin)
            IconButton(
              icon: const Icon(Icons.event_note),
              tooltip: l10n.myAppointments,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MyAppointmentsScreen()),
                );
              },
            ),
          TextButton(
            onPressed: () => context.read<LocaleCubit>().toggleLocale(),
            child: Text(
              currentLocale.languageCode == 'en' ? 'عربي' : 'English',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: l10n.logout,
            onPressed: () => context.read<AuthBloc>().add(LogoutEvent()),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: (val) {
                context.read<DoctorsBloc>().add(SearchDoctorsEvent(val));
              },
              decoration: InputDecoration(
                hintText: l10n.searchDoctors,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          context.read<DoctorsBloc>().add(const SearchDoctorsEvent(''));
                        },
                      )
                    : null,
              ),
            ),
          ),

          BlocBuilder<DoctorsBloc, DoctorsState>(
            builder: (context, state) {
              final selected = (state is DoctorsLoaded) ? state.selectedSpecialty : 'All';

              return SizedBox(
                height: 44,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: specialties.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final item = specialties[index];
                    final isSelected = item.toLowerCase() == selected.toLowerCase();

                    return ChoiceChip(
                      label: Text(item),
                      selected: isSelected,
                      selectedColor: const Color(0xFF0A6EBD),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      onSelected: (_) {
                        context.read<DoctorsBloc>().add(FilterBySpecialtyEvent(item));
                      },
                    );
                  },
                ),
              );
            },
          ),
          const SizedBox(height: 8),

          Expanded(
            child: BlocBuilder<DoctorsBloc, DoctorsState>(
              builder: (context, state) {
                if (state is DoctorsLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is DoctorsError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(state.message, style: const TextStyle(color: Colors.red)),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () => context.read<DoctorsBloc>().add(FetchDoctorsEvent()),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }
                if (state is DoctorsLoaded) {
                  final list = state.filteredDoctors;
                  if (list.isEmpty) {
                    return const Center(child: Text('No doctors found.'));
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final doctor = list[index];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DoctorDetailsScreen(doctor: doctor),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: CachedNetworkImage(
                                    imageUrl: doctor.imageUrl,
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                    placeholder: (_, __) => Container(
                                      width: 80,
                                      height: 80,
                                      color: Colors.grey[200],
                                      child: const Center(
                                          child: CircularProgressIndicator(strokeWidth: 2)),
                                    ),
                                    errorWidget: (_, __, ___) => Container(
                                      width: 80,
                                      height: 80,
                                      color: Colors.grey[200],
                                      child: const Icon(Icons.person, size: 40),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        doctor.name,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        doctor.specialty,
                                        style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          const Icon(Icons.star, color: Colors.amber, size: 16),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${doctor.rating}',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold, fontSize: 13),
                                          ),
                                          const Spacer(),
                                          Text(
                                            '${doctor.consultationFee} EGP',
                                            style: const TextStyle(
                                              color: Color(0xFF0A6EBD),
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}