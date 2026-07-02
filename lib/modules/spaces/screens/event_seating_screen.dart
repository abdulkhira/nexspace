import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/data/models/space/event_seat_model.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';

class EventSeatingScreen extends StatefulWidget {
  final int spaceId;
  final String? spaceTitle;

  const EventSeatingScreen({
    super.key,
    required this.spaceId,
    this.spaceTitle,
  });

  @override
  State<EventSeatingScreen> createState() => _EventSeatingScreenState();
}

class _EventSeatingScreenState extends State<EventSeatingScreen> {
  final DioClient _api = DioClient();

  bool _isLoading = true;
  String? _error;
  List<SeatingLayoutModel> _layouts = [];
  SeatingLayoutModel? _selectedLayout;

  // Selection states
  final Set<int> selectedSeatIds = {};
  final Map<int, EventSeatModel> selectedSeatsMap = {};

  // Polling and locking states
  Timer? _pollingTimer;
  Timer? _countdownTimer;
  Duration lockRemaining = Duration.zero;
  int? activeBookingId;
  double _bookingAmount = 0.0;
  bool isBooking = false;

  Razorpay? _razorpay;
  String _razorpayKey = Config.razorpayKey; // Default fallback key
  String? _qrData;

  double get totalSelectedPrice {
    return selectedSeatsMap.values.fold(0.0, (sum, seat) => sum + seat.price);
  }

  String get lockRemainingStr {
    final minutes =
        lockRemaining.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds =
        lockRemaining.inSeconds.remainder(60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay!.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onPaymentSuccess);
    _razorpay!.on(Razorpay.EVENT_PAYMENT_ERROR, _onPaymentError);

    _fetchLayouts();
    _fetchRazorpayKey();
    _startPolling();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _countdownTimer?.cancel();
    _razorpay?.clear();
    super.dispose();
  }

  Future<void> _fetchRazorpayKey() async {
    try {
      final response =
          await _api.post("${Config.baseUrlApi}${Config.paymentGateway}");
      if (response.data != null &&
          (response.data['Result'] == 'true' ||
              response.data['Result'] == true)) {
        final list = (response.data['paymentdata'] ??
            response.data['GatewayList']) as List?;
        if (list != null) {
          for (var item in list) {
            final titleStr =
                (item['title'] ?? item['name'] ?? '').toString().toLowerCase();
            if (titleStr.contains('razorpay')) {
              final attrs = item['attributes'];
              if (attrs != null && attrs.toString().isNotEmpty) {
                setState(() {
                  _razorpayKey = attrs.toString();
                });
              }
            }
          }
        }
      }
    } catch (e) {
      debugPrint("Error fetching payment gateway details: $e");
    }
  }

  Future<void> _fetchLayouts() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await _api.post(
        "${Config.baseUrlApi}/event_seating_layout",
        data: {
          'space_id': widget.spaceId,
        },
      );

      if (response.data != null && response.data['Result'] == true) {
        final seatingResponse = EventSeatingResponse.fromJson(response.data);
        setState(() {
          _layouts = seatingResponse.layoutList;
          if (_layouts.isNotEmpty) {
            if (_selectedLayout != null) {
              _selectedLayout = _layouts.firstWhere(
                (l) => l.layoutId == _selectedLayout!.layoutId,
                orElse: () => _layouts.first,
              );
            } else {
              _selectedLayout = _layouts.first;
            }
          }
          _isLoading = false;
        });
      } else {
        setState(() {
          _error =
              response.data?['ResponseMsg'] ?? 'Failed to load seating layouts';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error loading seating layouts: $e';
        _isLoading = false;
      });
    }
  }

  void _startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (mounted && !isBooking && activeBookingId == null) {
        _silentFetchLayouts();
      }
    });
  }

  Future<void> _silentFetchLayouts() async {
    try {
      final response = await _api.post(
        "${Config.baseUrlApi}/event_seating_layout",
        data: {
          'space_id': widget.spaceId,
        },
      );

      if (response.data != null && response.data['Result'] == true) {
        final seatingResponse = EventSeatingResponse.fromJson(response.data);
        if (mounted) {
          setState(() {
            _layouts = seatingResponse.layoutList;
            if (_selectedLayout != null) {
              _selectedLayout = _layouts.firstWhere(
                (l) => l.layoutId == _selectedLayout!.layoutId,
                orElse: () => _layouts.first,
              );
            }

            final currentLayoutSeats = _selectedLayout?.seats ?? [];
            final availableSeatIds = currentLayoutSeats
                .where((s) => s.status == 'available')
                .map((s) => s.seatId)
                .toSet();

            final toRemove = <int>[];
            for (var selectedId in selectedSeatIds) {
              if (!availableSeatIds.contains(selectedId)) {
                toRemove.add(selectedId);
              }
            }
            if (toRemove.isNotEmpty) {
              selectedSeatIds.removeAll(toRemove);
              for (var id in toRemove) {
                selectedSeatsMap.remove(id);
              }
              SnackbarHelper.showError(
                context,
                'Some of your selected seats are no longer available.',
              );
            }
          });
        }
      }
    } catch (e) {
      debugPrint("Silent poll failed: $e");
    }
  }

  Future<void> _bookSeats() async {
    if (selectedSeatIds.isEmpty) return;

    setState(() {
      isBooking = true;
    });

    try {
      final response = await _api.post(
        "${Config.baseUrlApi}/book_event_seats",
        data: {
          'uid': preferences.uid,
          'space_id': widget.spaceId,
          'seat_ids': selectedSeatIds.toList(),
        },
      );

      if (response.data != null && response.data['Result'] == true) {
        final bookingData = response.data['Booking'];
        final bookingId = bookingData['booking_id'] is int
            ? bookingData['booking_id'] as int
            : int.tryParse(bookingData['booking_id']?.toString() ?? '') ?? 0;
        final reservedUntilStr =
            bookingData['reserved_until']?.toString() ?? '';
        final reservedUntil = DateTime.tryParse(reservedUntilStr) ??
            DateTime.now().add(const Duration(minutes: 10));

        setState(() {
          activeBookingId = bookingId;
          _bookingAmount = bookingData['total_amount'] != null
              ? double.tryParse(bookingData['total_amount'].toString()) ?? 0.0
              : 0.0;
          _startLockTimer(reservedUntil);
          isBooking = false;
        });

        _startPayment();
      } else {
        setState(() {
          isBooking = false;
        });
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Booking Failed'),
            content: Text(response.data?['ResponseMsg'] ??
                'Could not lock selected seats. They might have been taken.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _fetchLayouts();
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      setState(() {
        isBooking = false;
      });
      SnackbarHelper.showError(context, 'Error: $e');
    }
  }

  void _startLockTimer(DateTime reservedUntil) {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final now = DateTime.now();
      final difference = reservedUntil.difference(now);
      if (difference.isNegative || difference == Duration.zero) {
        timer.cancel();
        _handleLockExpired();
      } else {
        if (mounted) {
          setState(() {
            lockRemaining = difference;
          });
        }
      }
    });
  }

  void _handleLockExpired() {
    if (mounted) {
      setState(() {
        activeBookingId = null;
        lockRemaining = Duration.zero;
        selectedSeatIds.clear();
        selectedSeatsMap.clear();
      });
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text('Lock Expired'),
          content: const Text(
              'Your temporary seat lock has expired. Please select seats again.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _fetchLayouts();
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _cancelBooking() async {
    if (activeBookingId == null) return;

    setState(() {
      isBooking = true;
    });

    try {
      await _api.post(
        "${Config.baseUrlApi}/confirm_seat_booking",
        data: {
          'booking_id': activeBookingId,
          'status': 'failed',
        },
      );

      setState(() {
        activeBookingId = null;
        _countdownTimer?.cancel();
        lockRemaining = Duration.zero;
        selectedSeatIds.clear();
        selectedSeatsMap.clear();
        isBooking = false;
      });

      _fetchLayouts();
    } catch (e) {
      setState(() {
        isBooking = false;
      });
      debugPrint("Cancel booking failed: $e");
    }
  }

  void _startPayment() {
    if (activeBookingId == null) return;

    final amountInt = (_bookingAmount * 100).toInt();

    String userEmail = '';
    String userContact = '';
    try {
      final userLoginStr = preferences.getString("UserLogin");
      if (userLoginStr.isNotEmpty) {
        final userData = jsonDecode(userLoginStr);
        final user = userData["UserLogin"] ?? userData["UserProfile"];
        if (user != null) {
          userEmail = user["email"]?.toString() ?? '';
          userContact = user["mobile"]?.toString() ?? '';
        }
      }
    } catch (_) {}

    final emailVal = userEmail.trim().isNotEmpty
        ? userEmail.trim()
        : preferences.getString('email').trim();
    final contactVal = userContact.trim().isNotEmpty
        ? userContact.trim()
        : preferences.getString('mobile').trim();

    final prefillMap = <String, String>{};
    if (emailVal.isNotEmpty) prefillMap['email'] = emailVal;
    if (contactVal.isNotEmpty) prefillMap['contact'] = contactVal;

    var options = {
      'key': _razorpayKey,
      'amount': amountInt,
      'name': 'NexSpace Event Booking',
      'description': 'Seats for ${widget.spaceTitle ?? "Event Space"}',
      if (prefillMap.isNotEmpty) 'prefill': prefillMap,
    };

    try {
      _razorpay!.open(options);
    } catch (e) {
      SnackbarHelper.showError(context, 'Could not initiate payment: $e');
    }
  }

  void _onPaymentSuccess(PaymentSuccessResponse response) async {
    if (activeBookingId == null) return;

    setState(() {
      isBooking = true;
    });

    try {
      final confirmResponse = await _api.post(
        "${Config.baseUrlApi}/confirm_seat_booking",
        data: {
          'booking_id': activeBookingId,
          'transaction_id': response.paymentId ??
              'tx_${DateTime.now().millisecondsSinceEpoch}',
          'status': 'success',
        },
      );

      if (confirmResponse.data != null &&
          confirmResponse.data['Result'] == true) {
        _countdownTimer?.cancel();
        final ticket = confirmResponse.data['Ticket'];
        final qrCode = ticket['ticket_qr_code']?.toString() ?? '';

        setState(() {
          _qrData = qrCode;
          isBooking = false;
        });
      } else {
        setState(() {
          isBooking = false;
        });
        SnackbarHelper.showError(
          context,
          confirmResponse.data?['ResponseMsg'] ?? 'Confirmation failed.',
        );
      }
    } catch (e) {
      setState(() {
        isBooking = false;
      });
      SnackbarHelper.showError(context, 'Confirmation error: $e');
    }
  }

  void _onPaymentError(PaymentFailureResponse response) {
    SnackbarHelper.showError(
      context,
      'Payment cancelled/failed: ${response.message ?? "User cancelled"}',
    );
    _cancelBooking();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_qrData != null) {
      return _buildTicketView(context, isDark);
    }

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF111E28) : LColors.background,
      appBar: LAppBar(title: widget.spaceTitle ?? "Book Seats"),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: LColors.teal))
          : _error != null
              ? _buildErrorView()
              : Column(
                  children: [
                    _buildSectionHeader(),
                    Expanded(child: _buildZoomableCanvas()),
                    _buildLegendPanel(isDark),
                    _buildBottomDrawer(isDark),
                  ],
                ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 60, color: LColors.red),
            const SizedBox(height: 16),
            Text(
              _error ?? "An error occurred",
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _fetchLayouts,
              child: const Text("Retry"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader() {
    if (_layouts.length <= 1) return const SizedBox.shrink();

    return Container(
      height: 50,
      margin: const EdgeInsets.only(top: 8, bottom: 4),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _layouts.length,
        itemBuilder: (context, index) {
          final layout = _layouts[index];
          final isSelected = _selectedLayout?.layoutId == layout.layoutId;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(layout.sectionName),
              selected: isSelected,
              selectedColor: LColors.teal.withOpacity(0.25),
              checkmarkColor: LColors.teal,
              labelStyle: TextStyle(
                color: isSelected ? LColors.teal : Colors.grey,
                fontWeight: FontWeight.bold,
              ),
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedLayout = layout;
                    selectedSeatIds.clear();
                    selectedSeatsMap.clear();
                  });
                }
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildZoomableCanvas() {
    if (_selectedLayout == null) {
      return const Center(
          child: Text("No seating layouts setup for this event."));
    }

    return InteractiveViewer(
      maxScale: 3.5,
      minScale: 0.7,
      boundaryMargin: const EdgeInsets.all(80),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: _buildGrid(_selectedLayout!),
        ),
      ),
    );
  }

  Widget _buildGrid(SeatingLayoutModel layout) {
    final seatMap = {for (var s in layout.seats) "${s.row}-${s.col}": s};
    List<Widget> rowWidgets = [];

    // Stage decoration
    rowWidgets.add(
      Container(
        margin: const EdgeInsets.only(bottom: 40),
        width: layout.colsCount * 44.0 + 80.0,
        height: 35,
        decoration: BoxDecoration(
          color: LColors.teal.withOpacity(0.08),
          borderRadius:
              const BorderRadius.vertical(bottom: Radius.circular(40)),
          border: Border.all(color: LColors.teal.withOpacity(0.25), width: 1.5),
        ),
        alignment: Alignment.center,
        child: const Text(
          "STAGE / FRONT AREA",
          style: TextStyle(
            color: LColors.teal,
            fontWeight: FontWeight.bold,
            letterSpacing: 4,
            fontSize: 11,
          ),
        ),
      ),
    );

    // Build row seats
    for (int r = 1; r <= layout.rowsCount; r++) {
      final rowLetter = String.fromCharCode(64 + r);
      List<Widget> colWidgets = [];

      // Left Row indicator
      colWidgets.add(
        Container(
          width: 30,
          alignment: Alignment.center,
          child: Text(
            rowLetter,
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 13),
          ),
        ),
      );

      for (int c = 1; c <= layout.colsCount; c++) {
        final seat = seatMap["$r-$c"];
        if (seat == null) {
          colWidgets.add(const SizedBox(width: 44, height: 44));
        } else {
          final isSelected = selectedSeatIds.contains(seat.seatId);
          colWidgets.add(_buildSeatItem(seat, isSelected));
        }
      }

      // Right Row indicator
      colWidgets.add(
        Container(
          width: 30,
          alignment: Alignment.center,
          child: Text(
            rowLetter,
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 13),
          ),
        ),
      );

      rowWidgets.add(
        Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: colWidgets,
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: rowWidgets,
      ),
    );
  }

  Widget _buildSeatItem(EventSeatModel seat, bool isSelected) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color color;
    Widget icon;
    Border? border;
    List<BoxShadow>? shadow;

    final isVIP =
        seat.seatNumber.toUpperCase().contains('VIP') || seat.price >= 150.0;

    if (seat.isBooked || seat.isBlocked) {
      color = isDark ? Colors.grey.shade800 : Colors.grey.shade300;
      icon = Icon(Icons.event_seat,
          color: isDark ? Colors.grey.shade600 : Colors.grey.shade500,
          size: 16);
    } else if (seat.isReserved) {
      color = isDark ? Colors.grey.shade900 : Colors.grey.shade100;
      border = Border.all(
          color: isDark ? Colors.grey.shade700 : Colors.grey.shade300);
      icon = Icon(Icons.lock_outline,
          color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
          size: 12);
    } else if (isSelected) {
      color = Colors.orange;
      icon = const Icon(Icons.event_seat, color: Colors.white, size: 16);
      border = Border.all(color: Colors.orange.shade700, width: 1.5);
    } else {
      if (isVIP) {
        color = isDark ? const Color(0xFF2D2310) : const Color(0xFFFFF9E6);
        border = Border.all(color: LColors.gold, width: 1.5);
        icon = const Icon(Icons.workspace_premium_rounded,
            color: LColors.gold, size: 16);
        shadow = [
          BoxShadow(
            color: LColors.gold.withOpacity(0.15),
            blurRadius: 4,
            spreadRadius: 0.5,
          )
        ];
      } else {
        color = isDark ? const Color(0xFF16252C) : Colors.white;
        border = Border.all(color: LColors.teal, width: 1.2);
        icon = const Icon(Icons.event_seat_outlined,
            color: LColors.teal, size: 16);
      }
    }

    return GestureDetector(
      onTap: () {
        if (seat.isBooked ||
            seat.isBlocked ||
            seat.isReserved ||
            activeBookingId != null) {
          return;
        }

        setState(() {
          if (isSelected) {
            selectedSeatIds.remove(seat.seatId);
            selectedSeatsMap.remove(seat.seatId);
          } else {
            selectedSeatIds.add(seat.seatId);
            selectedSeatsMap[seat.seatId] = seat;
          }
        });
      },
      child: Container(
        margin: const EdgeInsets.all(4),
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color,
          border: border,
          borderRadius: BorderRadius.circular(6),
          boxShadow: shadow,
        ),
        child: Center(child: icon),
      ),
    );
  }

  Widget _buildLegendPanel(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      color: isDark ? const Color(0xFF1E2E3D) : Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildLegendItem(
              const Icon(Icons.event_seat_outlined,
                  color: LColors.teal, size: 16),
              "General"),
          _buildLegendItem(
              const Icon(Icons.workspace_premium_rounded,
                  color: LColors.gold, size: 16),
              "VIP"),
          _buildLegendItem(
              const Icon(Icons.event_seat, color: Colors.orange, size: 16),
              "Selected"),
          _buildLegendItem(
              const Icon(Icons.event_seat, color: Colors.grey, size: 16),
              "Taken"),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Widget icon, String label) {
    return Row(
      children: [
        icon,
        const SizedBox(width: 4),
        Text(label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildBottomDrawer(bool isDark) {
    final hasActiveBooking = activeBookingId != null;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E2E3D) : Colors.white,
        border: Border(
            top: BorderSide(
                color: isDark ? Colors.white12 : Colors.grey.shade200)),
      ),
      child: SafeArea(
        top: false,
        child: hasActiveBooking
            ? _buildLockedBottomRow()
            : _buildSelectionBottomRow(),
      ),
    );
  }

  Widget _buildSelectionBottomRow() {
    final count = selectedSeatIds.length;
    final total = totalSelectedPrice;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              count == 0 ? "Select Seats" : "$count Selected",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 2),
            Text(
              "₹${total.toStringAsFixed(2)}",
              style: const TextStyle(
                color: LColors.teal,
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
            ),
          ],
        ),
        SizedBox(
          width: 160,
          child: LPrimaryButton(
            label: "Book Selected",
            loading: isBooking,
            onTap: count > 0 ? _bookSeats : null,
          ),
        ),
      ],
    );
  }

  Widget _buildLockedBottomRow() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_clock, color: LColors.red, size: 18),
            const SizedBox(width: 6),
            Text(
              "Seats locked for $lockRemainingStr",
              style: const TextStyle(
                color: LColors.red,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: isBooking ? null : _cancelBooking,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25)),
                ),
                child: const Text("Cancel",
                    style: TextStyle(
                        color: Colors.red, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: LPrimaryButton(
                label: "Pay ₹${_bookingAmount.toStringAsFixed(2)}",
                loading: isBooking,
                onTap: _startPayment,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTicketView(BuildContext context, bool isDark) {
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF111E28) : LColors.background,
      appBar: const LAppBar(title: "Booking Confirmed", showBack: false),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 36),
              ),
              const SizedBox(height: 16),
              Text(
                "Booking Successful!",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : LColors.textPrimary,
                  fontFamily: 'Satoshi-Bold',
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Your seats are successfully confirmed.",
                style: TextStyle(
                  fontSize: 14,
                  color: LColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E2E3D) : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: LShadows.card,
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "EVENT TICKET",
                                style: TextStyle(
                                  color: LColors.teal,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const Icon(Icons.local_activity_outlined,
                                  color: LColors.teal, size: 20),
                            ],
                          ),
                          const Divider(height: 24),
                          Text(
                            widget.spaceTitle ?? "NexSpace Event Space",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color:
                                  isDark ? Colors.white : LColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("SEAT(S)",
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: LColors.textSecondary)),
                                  const SizedBox(height: 4),
                                  Text(
                                    selectedSeatsMap.values
                                        .map((s) => s.seatNumber)
                                        .join(', '),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: isDark
                                          ? Colors.white
                                          : LColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text("TOTAL PRICE",
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: LColors.textSecondary)),
                                  const SizedBox(height: 4),
                                  Text(
                                    "₹${_bookingAmount.toStringAsFixed(2)}",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: isDark
                                          ? Colors.white
                                          : LColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: List.generate(
                        25,
                        (index) => Expanded(
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            height: 2,
                            color:
                                isDark ? Colors.white24 : Colors.grey.shade300,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: QrImageView(
                              data: _qrData!,
                              version: QrVersions.auto,
                              size: 160,
                              eyeStyle: const QrEyeStyle(
                                  eyeShape: QrEyeShape.square,
                                  color: Colors.black),
                              dataModuleStyle: const QrDataModuleStyle(
                                  dataModuleShape: QrDataModuleShape.square,
                                  color: Colors.black),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            "SCAN THIS QR AT THE ENTRANCE",
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: LPrimaryButton(
                  label: "Done",
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
