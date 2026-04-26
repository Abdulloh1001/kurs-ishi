import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:my_app/core/currency/currency_cubit.dart';
import 'package:my_app/core/i18n/locale_cubit.dart';
import 'package:my_app/features/cards/presentation/cubit/cards_cubit.dart';
import 'package:my_app/core/network/api_client.dart';
import 'package:my_app/core/network/api_session.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/core/theme/theme_cubit.dart';
import 'package:my_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:my_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:my_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:my_app/features/auth/domain/usecases/register_usecase.dart';
import 'package:my_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:my_app/features/events/data/repositories/events_repository_impl.dart';
import 'package:my_app/features/events/domain/repositories/events_repository.dart';
import 'package:my_app/features/events/domain/usecases/get_events_usecase.dart';
import 'package:my_app/features/events/presentation/cubit/events_cubit.dart';
import 'package:my_app/features/notifications/data/repositories/local_notification_repository.dart';
import 'package:my_app/features/notifications/domain/repositories/notification_repository.dart';
import 'package:my_app/features/notifications/domain/usecases/schedule_match_reminder_usecase.dart';
import 'package:my_app/features/profile/data/repositories/in_memory_profile_repository.dart';
import 'package:my_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:my_app/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:my_app/features/profile/domain/usecases/update_favorites_usecase.dart';
import 'package:my_app/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:my_app/features/stadium/data/repositories/in_memory_stadium_repository.dart';
import 'package:my_app/features/stadium/domain/repositories/stadium_repository.dart';
import 'package:my_app/features/stadium/domain/usecases/book_stadium_seat_usecase.dart';
import 'package:my_app/features/stadium/domain/usecases/calculate_seat_price_usecase.dart';
import 'package:my_app/features/stadium/domain/usecases/get_stadium_seats_page_usecase.dart';
import 'package:my_app/features/tickets/data/repositories/in_memory_tickets_repository.dart';
import 'package:my_app/features/tickets/domain/repositories/tickets_repository.dart';
import 'package:my_app/features/tickets/domain/usecases/create_ticket_usecase.dart';
import 'package:my_app/features/tickets/domain/usecases/get_tickets_usecase.dart';
import 'package:my_app/features/tickets/presentation/cubit/tickets_cubit.dart';
import 'package:my_app/shared/widgets/app_root.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final notificationRepository = LocalNotificationRepository();
  try {
    await notificationRepository.init();
  } catch (_) {
    // Keep app startup resilient on unsupported desktop notification setups.
  }

  runApp(TicketBookingApp(notificationRepository: notificationRepository));
}

class TicketBookingApp extends StatelessWidget {
  const TicketBookingApp({super.key, required this.notificationRepository});

  final NotificationRepository notificationRepository;

  @override
  Widget build(BuildContext context) {
    final apiSession = ApiSession();
    final apiClient = ApiClient(session: apiSession);

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ApiSession>(create: (_) => apiSession),
        RepositoryProvider<ApiClient>(create: (_) => apiClient),
        RepositoryProvider<AuthRepository>(
          create: (context) => AuthRepositoryImpl(
            context.read<ApiClient>(),
            context.read<ApiSession>(),
          ),
        ),
        RepositoryProvider<EventsRepository>(
          create: (context) => EventsRepositoryImpl(context.read<ApiClient>()),
        ),
        RepositoryProvider<StadiumRepository>(
          create: (context) =>
              InMemoryStadiumRepository(context.read<ApiClient>()),
        ),
        RepositoryProvider<TicketsRepository>(
          create: (context) =>
              InMemoryTicketsRepository(context.read<ApiClient>()),
        ),
        RepositoryProvider<ProfileRepository>(
          create: (context) =>
              InMemoryProfileRepository(context.read<ApiClient>()),
        ),
        RepositoryProvider<NotificationRepository>.value(
          value: notificationRepository,
        ),
        RepositoryProvider<LoginUseCase>(
          create: (context) => LoginUseCase(context.read<AuthRepository>()),
        ),
        RepositoryProvider<RegisterUseCase>(
          create: (context) => RegisterUseCase(context.read<AuthRepository>()),
        ),
        RepositoryProvider<GetEventsUseCase>(
          create: (context) =>
              GetEventsUseCase(context.read<EventsRepository>()),
        ),
        RepositoryProvider<GetStadiumSeatsPageUseCase>(
          create: (context) =>
              GetStadiumSeatsPageUseCase(context.read<StadiumRepository>()),
        ),
        RepositoryProvider<BookStadiumSeatUseCase>(
          create: (context) =>
              BookStadiumSeatUseCase(context.read<StadiumRepository>()),
        ),
        RepositoryProvider<CalculateSeatPriceUseCase>(
          create: (_) => const CalculateSeatPriceUseCase(),
        ),
        RepositoryProvider<CreateTicketUseCase>(
          create: (context) =>
              CreateTicketUseCase(context.read<TicketsRepository>()),
        ),
        RepositoryProvider<GetTicketsUseCase>(
          create: (context) =>
              GetTicketsUseCase(context.read<TicketsRepository>()),
        ),
        RepositoryProvider<GetProfileUseCase>(
          create: (context) =>
              GetProfileUseCase(context.read<ProfileRepository>()),
        ),
        RepositoryProvider<UpdateFavoritesUseCase>(
          create: (context) =>
              UpdateFavoritesUseCase(context.read<ProfileRepository>()),
        ),
        RepositoryProvider<ScheduleMatchReminderUseCase>(
          create: (context) => ScheduleMatchReminderUseCase(
            context.read<NotificationRepository>(),
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<LocaleCubit>(create: (_) => LocaleCubit()),
          BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()),
          BlocProvider<CurrencyCubit>(create: (_) => CurrencyCubit()),
          BlocProvider<CardsCubit>(create: (_) => CardsCubit()),
          BlocProvider<AuthCubit>(
            create: (context) => AuthCubit(
              context.read<AuthRepository>(),
              context.read<LoginUseCase>(),
              context.read<RegisterUseCase>(),
            ),
          ),
          BlocProvider<EventsCubit>(
            create: (context) => EventsCubit(context.read<GetEventsUseCase>()),
          ),
          BlocProvider<TicketsCubit>(
            create: (context) =>
                TicketsCubit(context.read<GetTicketsUseCase>()),
          ),
          BlocProvider<ProfileCubit>(
            create: (context) => ProfileCubit(
              context.read<GetProfileUseCase>(),
              context.read<UpdateFavoritesUseCase>(),
            ),
          ),
        ],
        child: BlocBuilder<LocaleCubit, AppLanguage>(
          builder: (context, language) {
            return BlocBuilder<ThemeCubit, ThemeMode>(
              builder: (context, themeMode) {
                return MaterialApp(
                  debugShowCheckedModeBanner: false,
                  title: 'SPORT ARENA TICKETING SYSTEM',
                  theme: AppTheme.light(),
                  darkTheme: AppTheme.dark(),
                  themeMode: themeMode,
                  locale: language.locale,
                  supportedLocales: const [
                    Locale('uz'),
                    Locale('en'),
                    Locale('ru'),
                  ],
                  localizationsDelegates: const [
                    GlobalMaterialLocalizations.delegate,
                    GlobalCupertinoLocalizations.delegate,
                    GlobalWidgetsLocalizations.delegate,
                  ],
                  home: const AppRoot(),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
