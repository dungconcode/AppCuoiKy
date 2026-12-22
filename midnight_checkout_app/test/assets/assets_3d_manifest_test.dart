import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _manifestPath = 'assets/data/assets_3d_manifest.json';
const _returnArrowPath = 'assets/models_3d/environment/return_arrow.glb';
const _edgeIconPath = 'assets/ui/two_phase/icon_return_edge_arrow.png';

const _playerClips = {
  'idle',
  'walk',
  'run',
  'collect',
  'blocked',
  'handover',
  'caught',
};
const _ghostClips = {'patrol', 'alert', 'chase', 'liberate'};
const _customerClips = {'idle', 'accept'};
const _itemIds = {
  'bento',
  'water',
  'milk',
  'battery',
  'bread',
  'noodles',
  'tissues',
  'flashlight',
  'manager_key',
};
const _wishIds = {
  'wishLighter',
  'wishSealedWater',
  'wishTowel',
  'wishRaincoat',
  'wishGiftNoodles',
  'wishDeskKey',
};
const _environmentIds = {
  'floor_basic',
  'floor_variant',
  'floor_start',
  'floor_checkpoint',
  'floor_exit',
  'shelf',
  'register',
  'wet_puddle',
  'flashlight_beam',
  'ghost_vision',
  'return_arrow',
};

Map<String, dynamic> _readGlb(File file) {
  final bytes = file.readAsBytesSync();
  final data = ByteData.sublistView(bytes);
  final path = file.path;
  expect(bytes.length, greaterThan(28), reason: path);
  expect(ascii.decode(bytes.sublist(0, 4)), 'glTF', reason: path);
  expect(data.getUint32(4, Endian.little), 2, reason: path);
  expect(data.getUint32(8, Endian.little), bytes.length, reason: path);
  final jsonLength = data.getUint32(12, Endian.little);
  expect(jsonLength % 4, 0, reason: path);
  expect(ascii.decode(bytes.sublist(16, 20)), 'JSON', reason: path);
  final binHeader = 20 + jsonLength;
  expect(binHeader + 8, lessThan(bytes.length), reason: path);
  final binLength = data.getUint32(binHeader, Endian.little);
  expect(
    data.getUint32(binHeader + 4, Endian.little),
    0x004e4942,
    reason: path,
  );
  expect(binHeader + 8 + binLength, bytes.length, reason: path);

  final document = jsonDecode(
    utf8.decode(bytes.sublist(20, binHeader)),
  ) as Map<String, dynamic>;
  expect(document['asset']['version'], '2.0', reason: path);
  final buffer = (document['buffers'] as List).single as Map;
  expect(buffer, isNot(contains('uri')), reason: path);
  final bufferLength = buffer['byteLength'] as int;
  expect(binLength - bufferLength, inInclusiveRange(0, 3), reason: path);
  for (final view in document['bufferViews'] as List) {
    final offset = (view['byteOffset'] as int?) ?? 0;
    expect(
      offset + (view['byteLength'] as int),
      lessThanOrEqualTo(bufferLength),
      reason: path,
    );
  }
  for (final image in (document['images'] as List?) ?? []) {
    expect(image, contains('bufferView'), reason: path);
    expect(image, isNot(contains('uri')), reason: path);
  }
  return document;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every 3D asset is packaged, valid GLB, and has the required clips', () {
    final manifest = jsonDecode(
      File(_manifestPath).readAsStringSync(),
    ) as Map<String, dynamic>;
    final entries = manifest['assets'] as Map<String, dynamic>;
    final ghosts = {for (var i = 1; i <= 6; i++) 'ghost0$i'};
    final customers = {for (var i = 1; i <= 6; i++) 'customer0$i'};
    expect(entries.keys.toSet(), {
      'linh',
      ...ghosts,
      ...customers,
      ..._itemIds,
      ..._wishIds,
      ..._environmentIds,
    });
    final formats = {
      'player': _playerClips,
      'ghosts': _ghostClips,
      'customers': _customerClips,
      'items': {'hover_spin'},
      'wishes': {'hover_spin'},
      'environment': <String>{},
    };
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final paths = <String>{};
    for (final entry in entries.entries) {
      final id = entry.key;
      final value = entry.value as Map<String, dynamic>;
      final category = switch (id) {
        'linh' => 'player',
        _ when ghosts.contains(id) => 'ghosts',
        _ when customers.contains(id) => 'customers',
        _ when _itemIds.contains(id) => 'items',
        _ when _wishIds.contains(id) => 'wishes',
        _ => 'environment',
      };
      final path = value['path'] as String;
      expect(paths.add(path), isTrue, reason: path);
      expect(value['category'], category, reason: id);
      expect(
        path,
        matches(
          '^assets/models_3d/$category'
          r'/[a-z0-9_]+[.]glb$',
        ),
      );
      expect(pubspec, contains('- assets/models_3d/$category/'));
      expect(
        value['scale'],
        isA<num>().having(
          (n) => n > 0 && n.isFinite,
          'positive and finite',
          isTrue,
        ),
      );
      expect(
        value['yOffset'],
        isA<num>().having((n) => n.isFinite, 'finite', isTrue),
      );
      final file = File(path);
      expect(file.existsSync(), isTrue, reason: path);
      expect(file.lengthSync(), value['byteSize'], reason: path);
      expect(file.lengthSync(), lessThan(400 * 1024), reason: path);
      final glb = _readGlb(file);
      final indexed = glb['accessors'] as List;
      final meshes = glb['meshes'] as List;
      var triangles = 0;
      for (final mesh in meshes) {
        for (final primitive in mesh['primitives'] as List) {
          expect(primitive['mode'] ?? 4, 4, reason: path);
          triangles +=
              ((indexed[primitive['indices'] as int]['count'] as int) ~/ 3);
          expect(primitive['attributes'], contains('POSITION'), reason: path);
          expect(primitive['attributes'], contains('NORMAL'), reason: path);
        }
      }
      expect(triangles, value['triangleCount'], reason: path);
      expect(triangles, inInclusiveRange(4, 3000), reason: path);
      final required = switch (id) {
        'wet_puddle' => {'ripple'},
        'return_arrow' => {'bob'},
        _ => formats[category]!,
      };
      final clips = (glb['animations'] as List?) ?? [];
      expect(clips.map((clip) => clip['name']).toSet(), required, reason: path);
      expect((value['clips'] as List).toSet(), required, reason: path);
      expect(clips.length, required.length, reason: path);
      for (final clip in clips) {
        expect(clip['channels'], isNotEmpty, reason: path);
        for (final sampler in clip['samplers'] as List) {
          expect(
            indexed[sampler['input'] as int]['count'],
            greaterThan(1),
            reason: path,
          );
        }
      }
      if (category == 'player' ||
          category == 'ghosts' ||
          category == 'customers') {
        final skin = (glb['skins'] as List).single as Map;
        expect(skin['joints'], hasLength(12), reason: path);
        final attrs = meshes.first['primitives'][0]['attributes'] as Map;
        expect(attrs, contains('JOINTS_0'), reason: path);
        expect(attrs, contains('WEIGHTS_0'), reason: path);
      }
    }
    final onDisk = Directory('assets/models_3d')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.glb'))
        .map((file) => file.path.replaceAll('\\', '/'))
        .toSet();
    expect(onDisk, paths);
    final boardSymbols = manifest['boardSymbols'] as Map<String, dynamic>;
    expect(
      boardSymbols.keys,
      containsAll(['#', '.', 'S', 'E', 'Q', 'G', '1-7']),
    );
    for (final target in boardSymbols.values) {
      final ids = target is List ? target : [target];
      expect(entries.keys, containsAll(ids));
    }
  });

  test('return arrow and transparent edge icon are bundled', () async {
    final bundleManifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    expect(
      bundleManifest.listAssets(),
      containsAll([_returnArrowPath, _edgeIconPath]),
    );

    final manifest = jsonDecode(File(_manifestPath).readAsStringSync()) as Map;
    final arrow = manifest['assets']['return_arrow'] as Map;
    expect(arrow['path'], _returnArrowPath);
    expect(arrow['scale'], 1);
    expect(arrow['yOffset'], 0);
    expect(arrow['loopClips'], ['bob']);
    final glb = _readGlb(File(_returnArrowPath));
    expect(glb['extensionsUsed'], contains('KHR_materials_unlit'));
    final nodes = glb['nodes'] as List;
    final clip = (glb['animations'] as List).single as Map;
    final targets = (clip['channels'] as List).map(
      (channel) => channel['target'] as Map,
    );
    expect(targets.map((target) => target['path']).toSet(), {
      'translation',
      'rotation',
    });
    expect(
      targets.map((target) => nodes[target['node'] as int]['name']).toSet(),
      {'ReturnArrow'},
    );

    final png = await rootBundle.load(_edgeIconPath);
    final codec = await ui.instantiateImageCodec(
      png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
    );
    addTearDown(codec.dispose);
    final frame = await codec.getNextFrame();
    addTearDown(frame.image.dispose);
    expect(frame.image.width, 128);
    expect(frame.image.height, 128);
    final pixels = (await frame.image.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    ))!;
    expect(
      pixels.getUint8(3),
      0,
      reason: 'The top-left corner is transparent.',
    );
    expect(
      pixels.getUint8((127 * 128 + 127) * 4 + 3),
      0,
      reason: 'The bottom-right corner is transparent.',
    );
    expect(
      pixels.getUint8((64 * 128 + 64) * 4 + 3),
      255,
      reason: 'The center of the arrow remains opaque.',
    );
  });
}
