import 'package:birrawrapped/components/action_card.dart';
import 'package:birrawrapped/components/custom_background.dart';
import 'package:birrawrapped/components/custom_small_title.dart';
import 'package:birrawrapped/components/monthly_wrapped_banner.dart';
import 'package:birrawrapped/components/wrapped_banner.dart';
import 'package:birrawrapped/providers/user_provider.dart';
import 'package:birrawrapped/services/wrapped_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
//import 'package:shared_preferences/shared_preferences.dart';

class ChooseActionScreen extends StatefulWidget {
  const ChooseActionScreen({Key? key}) : super(key: key);

  @override
  _ChooseActionScreenState createState() => _ChooseActionScreenState();
}

class _ChooseActionScreenState extends State<ChooseActionScreen> {
  int _daysLeft = 0;
  String _daysLeftText = "";
  bool _showWrappedBanner = false;
  bool _showMonthlyWrappedBanner = false;

  @override
  void initState() {
    super.initState();
    _checkWrapped();
  }

  Future<void> _checkWrapped() async {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final userId = context.read<UserProvider>().getUserId();
      final wrappedService = context.read<WrappedService>();

      final showBanner =
          await wrappedService.checkAndShowWrapped(context, userId);

      // Aquí monthly ja té el valor que ha retornat el backend
      print('📅 Monthly: ${wrappedService.monthly}');

      if (mounted) {
        setState(() => _showWrappedBanner = showBanner);
        setState(() => _showMonthlyWrappedBanner = wrappedService.monthly);
      }
    });
  }

  void getDaysLeft() {
    DateTime? date = context.read<UserProvider>().getStartDay();
    if (date == null) return; // la sessió s'acaba de tancar
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);
    DateTime finalDate = DateTime(date.year + 1, date.month, date.day);

    _daysLeft = finalDate.difference(today).inDays;

    if (_daysLeft > 1)
      _daysLeftText = "Falten $_daysLeft dies";
    else
      _daysLeftText = "Acaba avui!";
  }

  @override
  Widget build(BuildContext context) {
    getDaysLeft();
    final monthly = context.watch<WrappedService>().monthly;

    return Scaffold(
      body: Stack(
        children: [
          const CustomBackground(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    CustomSmallTitle(text: _daysLeftText),
                    // Banner del wrapped
                    if (_showWrappedBanner) WrappedBanner(),
                    if (monthly) MonthlyWrappedBanner(),
                    ActionCard(
                        text: "He begut",
                        imagePath: "assets/images/minimalist_beer.png",
                        onTap: () {
                          Navigator.pushNamed(context, '/chooseDrink');
                        }),
                    ActionCard(
                        text: "A jugar!",
                        imagePath: "assets/images/accio_jocs.png",
                        onTap: () {
                          print("Click a A JUGAR");
                        }),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
