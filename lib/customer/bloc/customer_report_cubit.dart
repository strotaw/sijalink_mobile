import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum CustomerReportStatus { diproses, selesai, dibatalkan }

class CustomerReport extends Equatable {
  final String id;
  final String title;
  final String description;
  final DateTime createdAt;
  final CustomerReportStatus status;
  final List<String> photos;

  const CustomerReport({
    required this.id,
    required this.title,
    required this.description,
    required this.createdAt,
    required this.status,
    this.photos = const [],
  });

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    createdAt,
    status,
    photos,
  ];
}

class CustomerReportState extends Equatable {
  final List<CustomerReport> reports;
  final String filter;
  final String query;
  final bool isLoading;
  final String? error;

  const CustomerReportState({
    this.reports = const [],
    this.filter = 'Semua',
    this.query = '',
    this.isLoading = false,
    this.error,
  });

  List<CustomerReport> get visible {
    final filtered = filter == 'Semua'
        ? reports
        : reports
              .where(
                (report) => switch (filter) {
                  'Diproses' => report.status == CustomerReportStatus.diproses,
                  'Selesai' => report.status == CustomerReportStatus.selesai,
                  'Dibatalkan' =>
                    report.status == CustomerReportStatus.dibatalkan,
                  _ => true,
                },
              )
              .toList();
    if (query.trim().isEmpty) return filtered;
    final q = query.trim().toLowerCase();
    return filtered
        .where(
          (r) =>
              r.title.toLowerCase().contains(q) ||
              r.id.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  List<Object?> get props => [reports, filter, query, isLoading, error];
}

/// Repository contract; API implementation can replace the demo source without
/// coupling screens or state management to HTTP details.
abstract interface class CustomerReportRepository {
  Future<List<CustomerReport>> fetchReports();
  Future<CustomerReport> createReport({
    required String title,
    required String description,
    required List<String> photos,
  });
}

/// Temporary local source used until customer endpoints are available.
class DemoCustomerReportRepository implements CustomerReportRepository {
  final List<CustomerReport> _reports = [
    CustomerReport(
      id: 'TKT-0142',
      title: 'WiFi putus tiap malam',
      description: 'Koneksi terputus setiap malam dan lampu LOS menyala.',
      createdAt: DateTime(2026, 10, 18, 19, 42),
      status: CustomerReportStatus.diproses,
    ),
    CustomerReport(
      id: 'TKT-0131',
      title: 'Internet lambat sore hari',
      description: 'Koneksi internet melambat setiap sore.',
      createdAt: DateTime(2026, 10, 11, 9, 15),
      status: CustomerReportStatus.selesai,
    ),
    CustomerReport(
      id: 'TKT-0143',
      title: 'Tagihan tercatat dua kali',
      description: 'Pembayaran bulan ini muncul dua kali di riwayat tagihan.',
      createdAt: DateTime(2026, 10, 1, 11, 30),
      status: CustomerReportStatus.dibatalkan,
    ),
  ];

  @override
  Future<List<CustomerReport>> fetchReports() async =>
      List.unmodifiable(_reports);

  @override
  Future<CustomerReport> createReport({
    required String title,
    required String description,
    required List<String> photos,
  }) async {
    final report = CustomerReport(
      id: 'TKT-${(DateTime.now().millisecondsSinceEpoch % 10000).toString().padLeft(4, '0')}',
      title: title,
      description: description,
      createdAt: DateTime.now(),
      status: CustomerReportStatus.diproses,
      photos: List.unmodifiable(photos),
    );
    _reports.insert(0, report);
    return report;
  }
}

class CustomerReportCubit extends Cubit<CustomerReportState> {
  CustomerReportCubit({CustomerReportRepository? repository})
    : _repository = repository ?? DemoCustomerReportRepository(),
      super(const CustomerReportState(isLoading: true)) {
    load();
  }

  final CustomerReportRepository _repository;

  Future<void> load() async {
    emit(
      CustomerReportState(
        reports: state.reports,
        filter: state.filter,
        query: state.query,
        isLoading: true,
      ),
    );
    try {
      final reports = await _repository.fetchReports();
      emit(
        CustomerReportState(
          reports: reports,
          filter: state.filter,
          query: state.query,
        ),
      );
    } catch (error) {
      emit(
        CustomerReportState(
          reports: state.reports,
          filter: state.filter,
          query: state.query,
          error: error.toString(),
        ),
      );
    }
  }

  void setFilter(String value) => emit(
    CustomerReportState(
      reports: state.reports,
      filter: value,
      query: state.query,
      isLoading: state.isLoading,
      error: state.error,
    ),
  );

  void search(String value) => emit(
    CustomerReportState(
      reports: state.reports,
      filter: state.filter,
      query: value,
      isLoading: state.isLoading,
      error: state.error,
    ),
  );

  Future<CustomerReport> add({
    required String title,
    required String description,
    required List<String> photos,
  }) async {
    final report = await _repository.createReport(
      title: title,
      description: description,
      photos: photos,
    );
    emit(
      CustomerReportState(
        reports: [report, ...state.reports],
        filter: state.filter,
        query: state.query,
        isLoading: false,
      ),
    );
    return report;
  }
}

/// Ringkasan akun pelanggan yang ditampilkan di dashboard, tagihan, dan profil.
class CustomerOverview extends Equatable {
  final String connectionStatus;
  final String planName;
  final String speed;
  final String monthlyPrice;
  final String dueDate;
  final String lastPaymentPeriod;
  final String address;
  final String phone;
  final String? maintenanceNotice;

  const CustomerOverview({
    required this.connectionStatus,
    required this.planName,
    required this.speed,
    required this.monthlyPrice,
    required this.dueDate,
    required this.lastPaymentPeriod,
    required this.address,
    required this.phone,
    this.maintenanceNotice,
  });

  @override
  List<Object?> get props => [
    connectionStatus,
    planName,
    speed,
    monthlyPrice,
    dueDate,
    lastPaymentPeriod,
    address,
    phone,
    maintenanceNotice,
  ];
}

abstract interface class CustomerOverviewRepository {
  Future<CustomerOverview> fetchOverview(String customerId);
}

class DemoCustomerOverviewRepository implements CustomerOverviewRepository {
  @override
  Future<CustomerOverview> fetchOverview(String customerId) async =>
      const CustomerOverview(
        connectionStatus: 'Terhubung',
        planName: 'Paket Josjis 2',
        speed: '45 Mbps',
        monthlyPrice: 'Rp250.000',
        dueDate: '24 Oktober 2026',
        lastPaymentPeriod: 'September 2026',
        address: 'Jl. Merpati No. 12, Timur',
        phone: '0812-3456-7890',
        maintenanceNotice: 'Sabtu, 24 Oktober pukul 07.00 sampai 10.00. Koneksi bisa terputus singkat',
      );
}

class CustomerOverviewCubit extends Cubit<CustomerOverview?> {
  CustomerOverviewCubit({
    required this.customerId,
    CustomerOverviewRepository? repository,
  }) : _repository = repository ?? DemoCustomerOverviewRepository(),
       super(null) {
    load();
  }

  final String customerId;
  final CustomerOverviewRepository _repository;

  Future<void> load() async {
    try {
      final overview = await _repository.fetchOverview(customerId);
      if (!isClosed) emit(overview);
    } catch (_) {
      if (!isClosed) emit(null);
    }
  }
}
