/// Shown from Settings → About. Matches docs/privacy.md.
const shoppedPrivacyNotice = '''
ShopIt stores your lists on this device. There is no ShopIt account.

Sharing is off until you turn it on. Create a code on one device and type that same code on the other. The code has two parts. The part after the dot is the key. ShopIt encrypts list contents with that key before they leave the device. The key is not sent over Wi-Fi and is not written into the cloud topic.

Creating, joining, or scanning that code turns Share on this Wi-Fi on, including on Windows. Lists also sync over the internet while the apps are open. Turn Share on this Wi-Fi off when this device should not be found on the local network. That choice stays off the next time the app opens.

On the same Wi-Fi, the other ShopIt receives only that encrypted copy, and only if it presents the same key. That local exchange happens when Share on this Wi-Fi is on. Over the internet, ShopIt publishes the encrypted copy to public MQTT brokers (broker.hivemq.com and broker.emqx.io), using an encrypted connection. The topic contains a random mailbox id, which is the part of the code before the dot. Those brokers and anyone who learns that id can download the encrypted copy. They cannot read the lists without the key. The brokers are testing services, not private storage.

Leave cloud sync while online to delete this device's stored copy. If the device is offline, the copy can remain until you leave again while online. Deleting the app does not by itself delete a copy already stored at the broker.

Use my location sends coordinates only when you tap it. The default place-name service is OpenStreetMap Nominatim. You can change that host in the tax settings. A US tax lookup also sends the location to ZipTax when you have saved your own ZipTax key. Location is not read in the background.

Scanning an unknown barcode sends that number to Open Food Facts. Known names stay on the device.

ShopIt does not show ads and does not include an analytics service.

Delete lists in the app. Nominatim, ZipTax, and Open Food Facts receive one-time requests. ShopIt cannot delete those requests afterward.

Source code: https://github.com/nuclearfessel/ShopIt
''';

/// Licenses for ShopIt and the third-party pieces shipped with it.
const shoppedLicenses = '''
ShopIt
Copyright (c) 2026 Fes Naqvi
Released under the MIT License. The full text is in the LICENSE file in the source repository.

Do-It Suite DS
ShopIt uses the Do-It Suite design system for theme, type, and icons
(https://github.com/nuclearfessel/Do-It-Suite-DS).

Google Material Symbols
The icons are Google Material Symbols (https://fonts.google.com/icons), Outlined style.
Settings uses the filled gear, the same icon TimeIt and MeasureIt use.
Material Symbols is licensed under the Apache License, Version 2.0. The license is at https://www.apache.org/licenses/LICENSE-2.0

Roboto
The Roboto font is licensed under the Apache License, Version 2.0. The license text is in assets/fonts/roboto_license.txt.

Hepta Slab
The Hepta Slab font is licensed under the SIL Open Font License, Version 1.1.

Plus Jakarta Sans
The Plus Jakarta Sans font is licensed under the SIL Open Font License, Version 1.1.

Open Food Facts
Product names looked up from a barcode come from Open Food Facts (https://world.openfoodfacts.org). That database is under the Open Database License. Product data is separate from ShopIt's MIT license. Credit: Open Food Facts contributors.

OpenStreetMap
Place names come from OpenStreetMap through Nominatim unless you choose another host. Place names © OpenStreetMap contributors. Nominatim's usage policy is at https://operations.osmfoundation.org/policies/nominatim/
''';
