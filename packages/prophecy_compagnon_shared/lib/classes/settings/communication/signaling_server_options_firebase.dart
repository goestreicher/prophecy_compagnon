/*
 * Copyright (C) 2026 Grégory Oestreicher
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU Affero General Public License as
 * published by the Free Software Foundation, either version 3 of the
 * License, or (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU Affero General Public License for more details.
 *
 * You should have received a copy of the GNU Affero General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:prophecy_compagnon_shared/classes/settings/communication/signaling_server_options.dart';

class SignalingServerOptionsFirebase extends SettingCommunicationSignalingServerOptions {
  SignalingServerOptionsFirebase({
    required this.options,
  });

  final FirebaseOptions options;
  bool initialized = false;

  @override
  SettingCommunicationSignalingServerOptions clone() {
    return SignalingServerOptionsFirebase.fromJson(toJson());
  }

  @override
  Future<void> apply() async {
    if(!initialized) {
      await Firebase.initializeApp(options: options);
      initialized = true;
      // TODO: remove this before publishing
      FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8080);
    }
  }

  factory SignalingServerOptionsFirebase.fromJson(Map<String, dynamic> json) =>
      SignalingServerOptionsFirebase(
        options: FirebaseOptions(
          apiKey: json['apiKey']!,
          appId: json['appId']!,
          messagingSenderId: json['messagingSenderId']!,
          projectId: json['projectId']!,
          authDomain: json['authDomain'],
          databaseURL: json['databaseURL'],
          storageBucket: json['storageBucket'],
          measurementId: json['measurementId'],
          recaptchaSiteKey: json['recaptchaSiteKey'],
          trackingId: json['trackingId'],
          deepLinkURLScheme: json['deepLinkURLScheme'],
          androidClientId: json['androidClientId'],
          iosClientId: json['iosClientId'],
          iosBundleId: json['iosBundleId'],
          appGroupId: json['appGroupId'],
        ),
      );

  @override
  Map<String, dynamic> toJson() => options.asMap;
}