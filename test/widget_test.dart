import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sugarcane_model_bundle/main.dart';
import 'package:sugarcane_model_bundle/models/chat_message.dart';
import 'package:sugarcane_model_bundle/screens/profile_screen.dart';
import 'package:sugarcane_model_bundle/services/advisory_service.dart';
import 'package:sugarcane_model_bundle/services/auth_service.dart';
import 'package:sugarcane_model_bundle/services/chat_service.dart';
import 'package:sugarcane_model_bundle/services/remote_sync_service.dart';
import 'package:sugarcane_model_bundle/services/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'App workflow: language -> register -> 5 sections -> clean Agri-Chat -> Reports & Profile land/storage info',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(const SugarcaneLeafApp());
      await tester.pumpAndSettle();

      // 1. Language picker
      expect(find.text('मराठी'), findsOneWidget);
      expect(find.text('हिंदी'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      // 2. Register
      expect(find.text('Farmer Sign In'), findsOneWidget);
      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name'),
        'Ramesh Patil',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Mobile Number or Email'),
        '9876543210',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'secret123',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirm Password'),
        'secret123',
      );

      await tester.ensureVisible(find.text('Register & Continue'));
      await tester.tap(find.text('Register & Continue'));
      await tester.pumpAndSettle();

      // 3. HomeShell 5 sections
      expect(find.text('Welcome, Ramesh Patil'), findsOneWidget);
      final bottomNav = find.byType(BottomNavigationBar);
      expect(bottomNav, findsOneWidget);

      // 4. Reports tab shows Farmer & Land + Data Storage summary
      await tester.tap(
        find.descendant(of: bottomNav, matching: find.text('Reports')),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Ramesh Patil'), findsWidgets);
      expect(find.textContaining('saved locally'), findsOneWidget);

      // 5. Agri-Chat tab has NO admin settings icon, has photo attach, and separates User vs Agri-Doctor
      await tester.tap(
        find.descendant(of: bottomNav, matching: find.text('Agri-Chat')),
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.add_a_photo_rounded), findsOneWidget);
      expect(find.byIcon(Icons.settings_rounded), findsNothing);

      // 6. Profile tab shows Farmer & Land Details + Your Data & Storage (no AI/DB settings!)
      await tester.tap(
        find.descendant(of: bottomNav, matching: find.text('Profile')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Farmer & Land Details'), findsOneWidget);
      expect(find.text('Optional Gemini API Key'), findsNothing);
      expect(find.text('Remote Database Endpoint URL'), findsNothing);

      final profileScrollable = find
          .descendant(
            of: find.byType(ProfileScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text('Your Data & Storage'),
        250,
        scrollable: profileScrollable,
      );
      expect(find.text('Your Data & Storage'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Logout'),
        300,
        scrollable: profileScrollable,
      );
      expect(find.text('Logout'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    },
  );

  test(
    'AuthService register, update land profile, logout, and login persist locally',
    () async {
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService();
      final sync = RemoteSyncService(
        storageService: storage,
        internetChecker: () async => false,
      );
      final auth = AuthService(storageService: storage, syncService: sync);

      final reg = await auth.register(
        fullName: 'Suresh Jadhav',
        identifier: 'suresh@farm.in',
        password: 'password123',
        confirmPassword: 'password123',
        village: 'Rahuri',
        farmAreaAcres: 3.5,
      );
      expect(reg.isSuccess, isTrue);

      await auth.updateProfile(
        fullName: 'Suresh Jadhav',
        village: 'Rahuri',
        farmAreaAcres: 4.0,
        soilType: 'Black Cotton',
        irrigationType: 'Drip',
        caneVariety: 'CoM 0265',
        plantingType: 'Adsali',
      );
      expect(auth.currentUser?.farmAreaGuntha, 160);
      expect(auth.currentUser?.caneVariety, 'CoM 0265');

      await auth.logout();
      expect(auth.isLoggedIn, isFalse);

      final okLogin = await auth.login(
        identifier: 'suresh@farm.in',
        password: 'password123',
      );
      expect(okLogin.isSuccess, isTrue);
      expect(auth.currentUser?.soilType, 'Black Cotton');
    },
  );

  testWidgets(
    'Chat gives honest no-internet message offline, uses AI online with context, and syncs local-first records to admin DB',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService();
      var internetAvailable = false;
      final uploadedPayloads = <Map<String, dynamic>>[];

      final mockHttp = MockClient((request) async {
        final uriStr = request.url.toString();
        if (uriStr.contains('generativelanguage.googleapis.com')) {
          return http.Response(
            jsonEncode({
              'candidates': [
                {
                  'content': {
                    'parts': [
                      {
                        'text':
                            '**Irrigation Tip:** For your 2.0 Acre Co 86032 plot, schedule drip irrigation every 3 days.',
                      },
                    ],
                  },
                },
              ],
            }),
            200,
          );
        }
        uploadedPayloads.add(
          jsonDecode(request.body) as Map<String, dynamic>,
        );
        return http.Response('{"ok":true}', 200);
      });

      final sync = RemoteSyncService(
        storageService: storage,
        httpClient: mockHttp,
        internetChecker: () async => internetAvailable,
        remoteDatabaseUrlOverride: 'https://api.example.com/sync',
      );
      final auth = AuthService(storageService: storage, syncService: sync);
      await auth.register(
        fullName: 'Anita Deshmukh',
        identifier: '9988776655',
        password: 'password123',
        confirmPassword: 'password123',
        farmAreaAcres: 2.0,
      );
      final uid = auth.currentUser!.id;

      final advisory = AdvisoryService(assetBundle: _DiskAssetBundle());
      await advisory.ensureLoaded(languageCode: 'en');
      final chatService = ChatService(
        advisoryService: advisory,
        httpClient: mockHttp,
        geminiApiKeyOverride: 'test-admin-key',
        internetChecker: () async => internetAvailable,
      );

      // 1. Offline: save user question locally & receive honest no-Internet message
      final userMsg = ChatMessage(
        id: 'm1',
        userId: uid,
        role: ChatRole.user,
        text: 'When should I irrigate my cane?',
        timestamp: DateTime.now(),
      );
      await storage.saveChatMessage(userMsg, userId: uid);

      final offlineReply = await chatService.sendMessage(
        userMessage: userMsg.text,
        history: const [],
        farmerProfile: auth.currentUser,
        userId: uid,
        languageCode: 'en',
      );
      expect(offlineReply.source, ChatSource.offline);
      expect(offlineReply.isError, isTrue);
      expect(
        offlineReply.text,
        contains("don't have Internet connectivity"),
      );
      await storage.saveChatMessage(offlineReply, userId: uid);

      final offlineOutcome = await sync.syncPending(userId: uid);
      expect(offlineOutcome, SyncOutcome.offline);
      expect(uploadedPayloads, isEmpty);

      // 2. Online: Gemini responds dynamically & local records sync to admin DB
      internetAvailable = true;
      final onlineReply = await chatService.sendMessage(
        userMessage: userMsg.text,
        history: [userMsg, offlineReply],
        farmerProfile: auth.currentUser,
        userId: uid,
        languageCode: 'en',
      );
      expect(onlineReply.source, ChatSource.gemini);
      expect(onlineReply.text, contains('Co 86032'));
      await storage.saveChatMessage(onlineReply, userId: uid);

      final onlineOutcome = await sync.syncPending(userId: uid);
      expect(onlineOutcome, SyncOutcome.synced);
      expect(uploadedPayloads.length, 1);
      expect(
        (uploadedPayloads.first['chat_messages'] as List).length,
        3,
      );

      final localAfterSync = await storage.loadChatHistory(userId: uid);
      expect(localAfterSync.every((m) => m.isSynced), isTrue);
    },
  );
}

class _DiskAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final bytes = File(key).readAsBytesSync();
    return ByteData.sublistView(bytes);
  }
}
