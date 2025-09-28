import 'dart:async';
import 'dart:html' as html; // Importing dart:html for web notifications

import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Countdown Timer with Web Notifications',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: CountdownTimerPage(),
    );
  }
}

class CountdownTimerPage extends StatefulWidget {
  const CountdownTimerPage({super.key});

  @override
  _CountdownTimerPageState createState() => _CountdownTimerPageState();
}

class _CountdownTimerPageState extends State<CountdownTimerPage> {
  Timer? _timer;
  int _start = 0;
  String _timeString = "00:00";
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void startCountdown(int duration) {
    setState(() {
      _start = duration;
      _timeString = formatDuration(duration);
    });

    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_start > 0) {
        setState(() {
          _start--;
          _timeString = formatDuration(_start);
        });
      } else {
        _timer?.cancel();
        showNotification();
      }
    });
  }

  String formatDuration(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secondsRemaining = (seconds % 60).toString().padLeft(2, '0');
    return "$minutes:$secondsRemaining";
  }

  void setCountdown() {
    int duration = int.tryParse(_controller.text) ?? 0;
    startCountdown(duration); // Use seconds directly
    _controller.clear();
  }

  @override
  void initState() {
    super.initState();
    requestNotificationPermission(); // Request notification permission on startup
  }

  void requestNotificationPermission() {
    if (html.Notification.supported) {
      html.Notification.requestPermission().then((permission) {
        if (permission != 'granted') {
          print('Notification permission denied.');
        }
      });
    } else {
      print('This browser does not support notifications.');
    }
  }

  void showNotification() {
    if (html.Notification.supported) {
      print('Showing notification...');
      html.Notification('Countdown Finished!',
          body: 'Your set countdown has ended.');
    } else {
      print('This browser does not support notifications.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Countdown Timer'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Set your countdown in seconds:',
              style: TextStyle(fontSize: 20),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _controller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Seconds', // Changed label to Seconds
                ),
              ),
            ),
            ElevatedButton(
              onPressed: setCountdown,
              child: Text('Start Countdown'),
            ),
            SizedBox(height: 20),
            Text(
              'Time left: $_timeString',
              style: TextStyle(fontSize: 36),
            ),
          ],
        ),
      ),
    );
  }
}
