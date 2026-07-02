class EventSeatModel {
  final int seatId;
  final String seatNumber;
  final int row;
  final int col;
  final String status; // 'available', 'reserved', 'booked', 'blocked'
  final double price;
  final DateTime? reservedUntil;

  EventSeatModel({
    required this.seatId,
    required this.seatNumber,
    required this.row,
    required this.col,
    required this.status,
    required this.price,
    this.reservedUntil,
  });

  factory EventSeatModel.fromJson(Map<String, dynamic> json) {
    return EventSeatModel(
      seatId: json['seat_id'] is int
          ? json['seat_id'] as int
          : int.tryParse(json['seat_id']?.toString() ?? '') ?? 0,
      seatNumber: json['seat_number']?.toString() ?? '',
      row: json['row'] is int
          ? json['row'] as int
          : int.tryParse(json['row']?.toString() ?? '') ?? 0,
      col: json['col'] is int
          ? json['col'] as int
          : int.tryParse(json['col']?.toString() ?? '') ?? 0,
      status: json['status']?.toString() ?? 'available',
      price: json['price'] != null
          ? double.tryParse(json['price'].toString()) ?? 0.0
          : 0.0,
      reservedUntil: json['reserved_until'] != null
          ? DateTime.tryParse(json['reserved_until'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'seat_id': seatId,
      'seat_number': seatNumber,
      'row': row,
      'col': col,
      'status': status,
      'price': price,
      'reserved_until': reservedUntil?.toIso8601String(),
    };
  }

  bool get isAvailable => status == 'available';
  bool get isReserved => status == 'reserved';
  bool get isBooked => status == 'booked';
  bool get isBlocked => status == 'blocked';
}

class SeatingLayoutModel {
  final int layoutId;
  final String sectionName;
  final String seatType; // 'vip', 'general', 'sponsor', 'workshop'
  final int rowsCount;
  final int colsCount;
  final List<EventSeatModel> seats;

  SeatingLayoutModel({
    required this.layoutId,
    required this.sectionName,
    required this.seatType,
    required this.rowsCount,
    required this.colsCount,
    required this.seats,
  });

  factory SeatingLayoutModel.fromJson(Map<String, dynamic> json) {
    var seatsList = json['seats'] as List? ?? [];
    return SeatingLayoutModel(
      layoutId: json['layout_id'] is int
          ? json['layout_id'] as int
          : int.tryParse(json['layout_id']?.toString() ?? '') ?? 0,
      sectionName: json['section_name']?.toString() ?? '',
      seatType: json['seat_type']?.toString() ?? 'general',
      rowsCount: json['rows_count'] is int
          ? json['rows_count'] as int
          : int.tryParse(json['rows_count']?.toString() ?? '') ?? 0,
      colsCount: json['cols_count'] is int
          ? json['cols_count'] as int
          : int.tryParse(json['cols_count']?.toString() ?? '') ?? 0,
      seats: seatsList.map((e) => EventSeatModel.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'layout_id': layoutId,
      'section_name': sectionName,
      'seat_type': seatType,
      'rows_count': rowsCount,
      'cols_count': colsCount,
      'seats': seats.map((e) => e.toJson()).toList(),
    };
  }
}

class EventSeatingResponse {
  final int responseCode;
  final bool result;
  final String responseMsg;
  final List<SeatingLayoutModel> layoutList;

  EventSeatingResponse({
    required this.responseCode,
    required this.result,
    required this.responseMsg,
    required this.layoutList,
  });

  factory EventSeatingResponse.fromJson(Map<String, dynamic> json) {
    var layouts = json['LayoutList'] as List? ?? [];
    return EventSeatingResponse(
      responseCode: json['ResponseCode'] is int
          ? json['ResponseCode'] as int
          : int.tryParse(json['ResponseCode']?.toString() ?? '') ?? 500,
      result: json['Result'] as bool? ?? false,
      responseMsg: json['ResponseMsg']?.toString() ?? '',
      layoutList: layouts.map((e) => SeatingLayoutModel.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }
}
