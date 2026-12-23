/* global MidnightBoard, MidnightThree */
(() => {
  const send = (message) => globalThis.MidnightBoard?.postMessage(message);
  const report = (error) => send('error:' + String(error));
  window.addEventListener('error', (event) => report(event.message || '3D script failed'));
  window.addEventListener('unhandledrejection', (event) => report(event.reason));

  if (!globalThis.MidnightThree) {
    report('Bundled Three.js engine could not load');
    return;
  }
  const T = globalThis.MidnightThree;
  const models = new Map();
  const requests = new Set();
  const entities = new Map();
  const staticNodes = new T.Group();
  const roof = new T.Group();
  const world = new T.Scene();
  world.add(staticNodes, roof);
  const overhead = new T.PerspectiveCamera(40, 1, .05, 100);
  const overheadPitch = T.MathUtils.degToRad(42);
  const eyes = new T.PerspectiveCamera(66, 1, .035, 32);
  const background = new T.Color();
  const fog = new T.Fog(0x152133, 8, 19);
  const neutral = new T.Color(0xe9f3ee);
  const haunted = new T.Color(0xb2b6e0);
  const hauntedAmbient = new T.Color(0xb6c2ff);
  const hauntedCeiling = new T.Color(0x8c9bed);
  const hauntedBackground = new T.Color(0x10162b);
  const ambient = new T.HemisphereLight(0xfff1de, 0x8b9fb7, 1.8);
  const ceiling = new T.DirectionalLight(0xffefda, 1.1);
  ceiling.position.set(-3, 9, 4);
  const torch = new T.SpotLight(0xffde9b, 0, 0, .27, .6, 1.25);
  const fixtureGeometry = new T.BoxGeometry(.64, .023, .12);
  const fixtureMaterial = new T.MeshBasicMaterial({color: 0xf1ead1});
  const ceilingColor = new T.Color(0x789197);
  // Low gondolas for the overhead view. They read as shelves from above and
  // never hide the item or person in the aisle behind them.
  const shelfParts = {
    base: [new T.BoxGeometry(1, .30, 1), 0x24525e],
    tray: [new T.BoxGeometry(.93, .03, .93), 0x12303a],
    goods: [new T.BoxGeometry(.17, 1, .30), 0xffffff],
    // Full-height version for the first-person view.
    wall: [new T.BoxGeometry(1, 1.16, 1), 0x24525e],
    lip: [new T.BoxGeometry(.98, .035, .07), 0xe9ece0],
    pack: [new T.BoxGeometry(1, 1, .05), 0xffffff],
  };
  for (const part of Object.values(shelfParts)) {
    part[1] = new T.MeshLambertMaterial({color: part[1]});
    part[1].userData.mcColor = part[1].color.clone();
  }
  const goodsColors = [0xf0bd62, 0xd9705f, 0x7fd6b8, 0xe9f4e9, 0xd99a6c, 0x5ba3b8]
    .map((hex) => new T.Color(hex));
  world.add(ambient, ceiling, torch, torch.target);
  const loader = new T.GLTFLoader();
  const yaw = {down: 0, right: Math.PI / 2, up: Math.PI, left: -Math.PI / 2};
  const vectors = {down: [0, 1], right: [1, 0], up: [0, -1], left: [-1, 0]};
  const baseModels = [
    'linh', 'register', 'floor_basic', 'floor_variant', 'floor_start',
    'floor_checkpoint', 'floor_exit', 'wet_puddle', 'ghost_vision', 'flashlight_beam',
  ];
  const eyeAim = new T.Vector3();
  const returnEdgeArrow = document.getElementById('return-edge-arrow');
  const returnMarkerWorld = new T.Vector3();
  const returnMarkerInView = new T.Vector3();
  const returnMarkerNdc = new T.Vector3();
  const boardTint = new T.Color();
  let renderer, frame, staticKey, run, oldPhase, previousTime, receivedAt, first;
  let drawnRun;
  let aimAngle;
  let cueSerial;
  let cue, cueTime = 0;
  let mood = 0;
  let visualTime = 0;
  let frameVersion = 0;
  let gridVersion = -1;
  let shownX;
  let shownZ;
  let drawnVersion = -1;
  let stopped = false;
  let overheadFocusX;
  let overheadFocusZ;
  let overheadYaw = 0;
  let overheadTilt = overheadPitch;

  function tint(material, color) {
    const base = material.userData.mcColor;
    if (base) material.color.copy(base).multiply(color);
  }

  function prepare(root, id) {
    root.traverse((node) => {
      if (!node.isMesh) return;
      // The reference GLBs intentionally preserve color with unlit textures.
      // Light the opaque shop/people textures while leaving supernatural VFX self-lit.
      const supernatural = id.startsWith('ghost') ||
        ['wet_puddle', 'flashlight_beam', 'return_arrow'].includes(id);
      if (node.material.isMeshBasicMaterial && !supernatural) {
        const original = node.material;
        node.material = new T.MeshLambertMaterial({
          name: original.name,
          color: original.color,
          map: original.map,
          side: original.side,
          alphaTest: original.alphaTest,
        });
        original.dispose();
      }
      if (supernatural && node.material.transparent) node.material.depthWrite = false;
      if (id === 'shelf' && !node.material.map) node.material.color.multiplyScalar(.72);
      node.material.userData.mcColor = node.material.color.clone();
    });
    if (id === 'return_arrow') {
      // Keep the airborne arrow legible through tall shelves. The separate
      // floor ring remains depth-tested, on the actual destination tile.
      root.getObjectByName('ReturnArrow')?.traverse((node) => {
        if (!node.isMesh) return;
        node.material.depthTest = false;
        node.material.depthWrite = false;
        node.material.transparent = true;
        node.renderOrder = 100;
      });
    }
  }

  function request(id) {
    if (!requests.has(id)) {
      requests.add(id);
      send('need:' + id);
    }
    return models.has(id);
  }

  function register(id, base64, scale, yOffset) {
    const binary = Uint8Array.from(atob(base64), (char) => char.charCodeAt(0));
    loader.parse(binary.buffer, '', (gltf) => {
      if (stopped) return;
      prepare(gltf.scene, id);
      models.set(id, {root: gltf.scene, clips: gltf.animations, scale, yOffset});
    }, (error) => report(`${id}: ${error}`));
  }

  function discard(entry) {
    world.remove(entry.group);
    entry.mixer?.stopAllAction();
    entry.mixer?.uncacheRoot(entry.object);
    // Geometry and textures belong to the cached GLB and can be shared.
    entry.privateMaterials.forEach((material) => material.dispose());
  }

  function entity(key, model) {
    const stored = entities.get(key);
    if (stored) return stored;
    const asset = models.get(model);
    const object = T.cloneSkeleton(asset.root);
    const group = new T.Group();
    group.add(object);
    object.scale.setScalar(asset.scale);
    object.position.y = asset.yOffset;
    const privateMaterials = [];
    object.traverse((node) => {
      if (!node.isMesh) return;
      // Independent ghost visibility. Other instances share immutable materials.
      if (model.startsWith('ghost0')) {
        const sourceMaterial = node.material;
        node.material = sourceMaterial.clone();
        privateMaterials.push(node.material);
        node.material.userData.baseOpacity = node.material.opacity;
      }
      if (node.isSkinnedMesh) node.frustumCulled = false;
    });
    const entry = {
      key, model, group, object, asset, privateMaterials,
      mixer: asset.clips.length ? new T.AnimationMixer(object) : null,
      clip: null, action: null, initialized: false, removedAt: null,
    };
    entities.set(key, entry);
    world.add(group);
    return entry;
  }

  function animate(entry, clip, dt, reduced, once = false, progress = null) {
    if (!entry.mixer) return;
    if (clip !== entry.clip) {
      const next = entry.asset.clips.find((item) => item.name === clip);
      if (!next) return;
      entry.action?.stop();
      entry.clip = clip;
      entry.action = entry.mixer.clipAction(next);
      entry.action.reset();
      entry.action.setLoop(once ? T.LoopOnce : T.LoopRepeat, once ? 1 : Infinity);
      entry.action.clampWhenFinished = once;
      entry.action.play();
    }
    if (progress != null) {
      entry.mixer.setTime(entry.action.getClip().duration * Math.min(progress, .999));
    } else {
      entry.mixer.update(reduced && !once ? 0 : dt);
    }
  }

  function orient(group, facing, dt, instant) {
    const desired = yaw[facing] ?? 0;
    const delta = desired - group.rotation.y;
    group.rotation.y += Math.atan2(Math.sin(delta), Math.cos(delta)) *
      (instant ? 1 : 1 - Math.exp(-18 * dt));
  }

  function gridObjects(data) {
    if (gridVersion === frameVersion) return;
    gridVersion = frameVersion;
    const key = JSON.stringify([data.run, data.grid, data.checkpoints]);
    if (staticKey === key) return;
    staticKey = key;
    for (const object of [...staticNodes.children]) {
      staticNodes.remove(object);
      object.dispose(); // Instancing buffer only, not the cached GLB geometry.
    }
    for (const object of [...roof.children]) {
      roof.remove(object);
      object.dispose();
      if (object.material !== fixtureMaterial) object.material.dispose();
    }
    const byModel = new Map();
    const add = (model, at, angle = 0) => {
      if (!byModel.has(model)) byModel.set(model, []);
      byModel.get(model).push([at, angle]);
    };
    const shelves = [];
    const checkpoints = new Set(data.checkpoints.map((at) => at.join(',')));
    for (const [row, line] of data.grid.entries()) {
      for (const [col, cell] of [...line].entries()) {
        const at = [col, row];
        const isExit = col === data.exit[0] && row === data.exit[1];
        const isStart = col === data.start[0] && row === data.start[1];
        const floor = isExit ? 'floor_exit' : isStart ? 'floor_start' :
          checkpoints.has(at.join(',')) ? 'floor_checkpoint' :
            (row * 7 + col * 11) % 7 === 3 ? 'floor_variant' : 'floor_basic';
        add(floor, at);
        if (cell === '#') {
          const horizontal = line[col - 1] === '#' || line[col + 1] === '#';
          const vertical = data.grid[row - 1]?.[col] === '#' || data.grid[row + 1]?.[col] === '#';
          shelves.push([col, row, vertical && !horizontal]);
        }
      }
    }
    add('register', data.exit);
    const transform = new T.Object3D();
    const matrix = new T.Matrix4();
    for (const [id, placements] of byModel) {
      const asset = models.get(id);
      asset.root.updateMatrixWorld(true);
      asset.root.traverse((node) => {
        if (!node.isMesh) return;
        const batch = new T.InstancedMesh(node.geometry, node.material, placements.length);
        placements.forEach(([[x, z], angle], i) => {
          transform.position.set(x, asset.yOffset, z);
          transform.rotation.y = angle;
          transform.scale.setScalar(asset.scale);
          transform.updateMatrix();
          matrix.multiplyMatrices(transform.matrix, node.matrixWorld);
          batch.setMatrixAt(i, matrix);
        });
        batch.computeBoundingSphere();
        staticNodes.add(batch);
      });
    }
    addLowShelves(shelves);
    addTallShelves(shelves, data.grid);
    // Reuse the store's tile GLB for the ceiling seen from eye level.
    const size = data.grid.length;
    const tile = models.get('floor_basic');
    tile.root.updateMatrixWorld(true);
    tile.root.traverse((node) => {
      if (!node.isMesh) return;
      const material = node.material.clone();
      material.userData.mcColor = node.material.color.clone().multiply(ceilingColor);
      const tiles = new T.InstancedMesh(node.geometry, material, size * size);
      transform.rotation.set(Math.PI, 0, 0);
      transform.scale.setScalar(1);
      for (let index = 0; index < size * size; index++) {
        transform.position.set(index % size, 1.52, Math.floor(index / size));
        transform.updateMatrix();
        matrix.multiplyMatrices(transform.matrix, node.matrixWorld);
        tiles.setMatrixAt(index, matrix);
      }
      tiles.computeBoundingSphere();
      roof.add(tiles);
    });
    const rows = [1, Math.floor(size / 2), size - 2];
    const columns = [Math.floor(size / 3), Math.floor(size * 2 / 3)];
    const fixtures = new T.InstancedMesh(fixtureGeometry, fixtureMaterial,
      rows.length * columns.length);
    transform.rotation.set(0, 0, 0);
    let index = 0;
    for (const z of rows) {
      for (const x of columns) {
        transform.position.set(x, 1.49, z);
        transform.updateMatrix();
        fixtures.setMatrixAt(index++, transform.matrix);
      }
    }
    roof.add(fixtures);
  }

  function addLowShelves(cells) {
    const place = new T.Object3D();
    const batch = (name, count) => {
      const mesh = new T.InstancedMesh(...shelfParts[name], count);
      mesh.userData.lowShelf = true;
      staticNodes.add(mesh);
      return mesh;
    };
    const base = batch('base', cells.length);
    const tray = batch('tray', cells.length);
    const goods = batch('goods', cells.length * 8);
    cells.forEach(([x, z, turned], cell) => {
      place.scale.setScalar(1);
      place.rotation.y = 0;
      place.position.set(x, .15, z);
      place.updateMatrix();
      base.setMatrixAt(cell, place.matrix);
      place.position.y = .30;
      place.updateMatrix();
      tray.setMatrixAt(cell, place.matrix);
      for (let i = 0; i < 8; i++) {
        const seed = (x * 73 + z * 151 + i * 37) % 97;
        const along = ((i % 4) - 1.5) * .22;
        const across = i < 4 ? -.21 : .21;
        const height = .10 + (seed % 5) * .025;
        place.position.set(x + (turned ? across : along), .31 + height / 2,
          z + (turned ? along : across));
        place.rotation.y = turned ? Math.PI / 2 : 0;
        place.scale.set(1, height, 1);
        place.updateMatrix();
        goods.setMatrixAt(cell * 8 + i, place.matrix);
        // Pairs of neighbours share a product, like faced-up stock.
        goods.setColorAt(cell * 8 + i,
          goodsColors[(x * 5 + z * 3 + (i >> 1)) % goodsColors.length]);
      }
    });
    for (const mesh of [base, tray, goods]) mesh.computeBoundingSphere();
  }

  function addTallShelves(cells, grid) {
    const faces = [];
    for (const [x, z] of cells) {
      for (const [dx, dz] of Object.values(vectors)) {
        const next = grid[z + dz]?.[x + dx];
        if (next && next !== '#') faces.push([x, z, dx, dz]);
      }
    }
    const place = new T.Object3D();
    const batch = (name, count) => {
      const mesh = new T.InstancedMesh(...shelfParts[name], count);
      mesh.userData.tallShelf = true;
      staticNodes.add(mesh);
      return mesh;
    };
    const wall = batch('wall', cells.length);
    cells.forEach(([x, z], i) => {
      place.position.set(x, .58, z);
      place.updateMatrix();
      wall.setMatrixAt(i, place.matrix);
    });
    const lip = batch('lip', faces.length * 3);
    const pack = batch('pack', faces.length * 12);
    faces.forEach(([x, z, dx, dz], face) => {
      place.rotation.y = Math.atan2(dx, dz);
      for (let row = 0; row < 3; row++) {
        const y = .12 + row * .34;
        place.scale.setScalar(1);
        place.position.set(x + dx * .51, y, z + dz * .51);
        place.updateMatrix();
        lip.setMatrixAt(face * 3 + row, place.matrix);
        for (let i = 0; i < 4; i++) {
          const seed = (x * 73 + z * 151 + dx * 11 + dz * 29 + row * 41 + i * 37 + 97) % 97;
          const height = .17 + (seed % 4) * .025;
          const side = (i - 1.5) * .235;
          place.scale.set(.15 + (seed % 3) * .02, height, 1);
          // The local X axis of a face turned towards (dx, dz) is (dz, -dx).
          place.position.set(x + dx * .505 + dz * side, y + .018 + height / 2,
            z + dz * .505 - dx * side);
          place.updateMatrix();
          const index = face * 12 + row * 4 + i;
          pack.setMatrixAt(index, place.matrix);
          pack.setColorAt(index,
            goodsColors[(x * 5 + z * 3 + row * 2 + dx + (i >> 1) + 7) % goodsColors.length]);
        }
      }
    });
    for (const mesh of [wall, lip, pack]) mesh.computeBoundingSphere();
  }

  function easeGhost(data, elapsed) {
    if (!data.from || !data.moveDuration) return data.at;
    const t = Math.min(1, Math.max(0, (data.moveAge + elapsed) / data.moveDuration));
    return data.at.map((to, i) => data.from[i] + (to - data.from[i]) * t);
  }

  function frameOverhead(size, aspect, px, pz, yawDegrees, tiltDegrees, dt, instant) {
    const sin = Math.sin(overheadPitch);
    const halfFov = Math.tan(T.MathUtils.degToRad(overhead.fov / 2));
    // At Linh's height, frame roughly six cells across. A tall viewport
    // zooms slightly closer so the extra height doesn't expose more aisle ends.
    const width = Math.min(6, Math.max(5.5, size * aspect * sin * 1.12));
    const distance = width / (2 * halfFov * aspect);
    const depth = width / (aspect * sin);
    const xInset = Math.min(size / 2, width * .44);
    const farInset = Math.min(size * .34, depth * .50);
    const nearInset = Math.min(size * .32, depth * .39);
    const targetX = T.MathUtils.clamp(px, xInset - .5, size - .5 - xInset);
    const targetZ = T.MathUtils.clamp(pz, farInset - .5, size - .5 - nearInset);
    const resized = overhead.aspect !== aspect;
    const targetYaw = T.MathUtils.degToRad(yawDegrees ?? 0);
    const targetTilt = T.MathUtils.degToRad(T.MathUtils.clamp(tiltDegrees ?? 42, 28, 78));
    if (instant || resized || overheadFocusX == null || overheadFocusZ == null) {
      overheadFocusX = targetX;
      overheadFocusZ = targetZ;
      overheadYaw = targetYaw;
      overheadTilt = targetTilt;
    } else {
      const follow = 1 - Math.exp(-8 * dt);
      overheadFocusX = T.MathUtils.lerp(overheadFocusX, targetX, follow);
      overheadFocusZ = T.MathUtils.lerp(overheadFocusZ, targetZ, follow);
      const turn = targetYaw - overheadYaw;
      overheadYaw += Math.atan2(Math.sin(turn), Math.cos(turn)) * follow;
      overheadTilt = T.MathUtils.lerp(overheadTilt, targetTilt, follow);
    }
    const targetY = .5;
    const horizontal = distance * Math.cos(overheadTilt);
    overhead.position.set(
      overheadFocusX + horizontal * Math.sin(overheadYaw),
      targetY + distance * Math.sin(overheadTilt),
      overheadFocusZ + horizontal * Math.cos(overheadYaw),
    );
    overhead.lookAt(overheadFocusX, targetY, overheadFocusZ);
    if (resized) {
      overhead.aspect = aspect;
      overhead.updateProjectionMatrix();
    }
  }

  function placeReturnEdgeArrow(target, camera, width, height, minimapCorner) {
    if (!target || !returnEdgeArrow.naturalWidth) {
      returnEdgeArrow.style.visibility = 'hidden';
      return;
    }

    camera.updateMatrixWorld();
    // Project the center of the hovering marker on the target tile.
    returnMarkerWorld.set(target[0], .75, target[1]);
    returnMarkerInView.copy(returnMarkerWorld).applyMatrix4(camera.matrixWorldInverse);
    const behind = returnMarkerInView.z >= -camera.near;
    returnMarkerNdc.copy(returnMarkerWorld).project(camera);
    if (!behind && Math.abs(returnMarkerNdc.x) <= .90 &&
        Math.abs(returnMarkerNdc.y) <= .90 && returnMarkerNdc.z <= 1) {
      returnEdgeArrow.style.visibility = 'hidden';
      return;
    }

    // Perspective division flips signs behind the eye. Use camera-space
    // components there so right stays right. Point down if directly behind.
    let dx = behind
      ? returnMarkerInView.x * camera.projectionMatrix.elements[0] * width / 2
      : returnMarkerNdc.x * width / 2;
    let dy = behind
      ? -returnMarkerInView.y * camera.projectionMatrix.elements[5] * height / 2
      : -returnMarkerNdc.y * height / 2;
    if (behind && camera === eyes) {
      // A tile directly behind the player points back down the screen.
      dy = Math.abs(returnMarkerInView.x) < .08 ? height : 0;
    }
    if (!Number.isFinite(dx) || !Number.isFinite(dy) || Math.hypot(dx, dy) < .01) {
      dx = 0;
      dy = 1;
    }
    const radius = returnEdgeArrow.offsetWidth / 2;
    const safeX = Math.max(1, width / 2 - radius - 20);
    const safeY = Math.max(1, height / 2 - radius - 20);
    const scale = 1 / Math.max(Math.abs(dx) / safeX, Math.abs(dy) / safeY);
    let x = width / 2 + dx * scale - radius;
    let y = height / 2 + dy * scale - radius;
    if (minimapCorner && x + radius * 2 > width - minimapCorner &&
        y < minimapCorner) {
      // Stay on the same edge, but clear the corner covered by the minimap.
      if (Math.abs(dx) / safeX >= Math.abs(dy) / safeY) {
        y = Math.min(minimapCorner + 4, height - radius * 2);
      } else {
        x = Math.max(0, width - minimapCorner - radius * 2 - 4);
      }
    }
    const angle = Math.atan2(dy, dx);
    returnEdgeArrow.style.transform = `translate3d(${x}px,${y}px,0) rotate(${angle}rad)`;
    returnEdgeArrow.style.visibility = 'visible';
  }

  function render(now) {
    if (stopped) return;
    requestAnimationFrame(render);
    const wallDt = previousTime == null ? 0 : Math.min(.08, (now - previousTime) / 1000);
    previousTime = now;
    if (!frame || document.hidden) return;
    const data = frame;
    const settled = shownX != null &&
      Math.hypot(data.player.at[0] - shownX, data.player.at[1] - shownZ) < .004;
    if (data.paused && settled && drawnVersion === frameVersion &&
        !renderer.userData.needsSize) return;
    const required = [
      ...baseModels, ...data.items.map((item) => item.model),
      ...data.ghosts.map((ghost) => ghost.model), ...(data.customer ? [data.customer] : []),
    ];
    // Queue every missing model at once, including through restore into phase two.
    if (!required.map(request).every(Boolean)) return;
    gridObjects(data);
    const differentRun = data.run !== run;
    if (differentRun) {
      for (const sceneEntity of entities.values()) discard(sceneEntity);
      entities.clear();
      cue = null;
      cueSerial = data.player.cueSerial;
      aimAngle = undefined;
      run = data.run;
    }
    const dt = data.paused ? 0 : wallDt;
    visualTime += dt;
    if (data.player.cueSerial !== cueSerial) {
      cue = data.player.cue;
      cueSerial = data.player.cueSerial;
      cueTime = visualTime;
    }
    const playerEntry = entity('actor:linh', 'linh');
    // Positions arrive unevenly over the platform channel. Glide towards the
    // newest one so Linh and the camera never step or jitter.
    const [toX, toZ] = data.player.at;
    if (differentRun || data.reduced || shownX == null ||
        Math.hypot(toX - shownX, toZ - shownZ) > 1.5) {
      shownX = toX;
      shownZ = toZ;
    } else {
      const glide = 1 - Math.exp(-24 * wallDt);
      shownX += (toX - shownX) * glide;
      shownZ += (toZ - shownZ) * glide;
    }
    const px = shownX;
    const pz = shownZ;
    const win = data.player.victoryProgress ?? 0;
    const hit = data.player.defeatProgress;
    const bumpOrCollect = cue && visualTime - cueTime < (cue === 'blocked' ? .43 : .85);
    const story = ['caught', 'handover'].includes(data.player.clip);
    const playerClip = !story && bumpOrCollect ? cue : data.player.clip;
    playerEntry.group.position.set(px, win > 0 && !data.reduced ? Math.abs(Math.sin(win * 6.283)) * .35 : 0, pz);
    const cameraChanged = first !== data.firstPerson;
    first = data.firstPerson;
    playerEntry.group.visible = !first;
    orient(playerEntry.group, data.player.facing, dt, differentRun || data.reduced);
    animate(playerEntry, playerClip, dt, data.reduced, story || bumpOrCollect, hit);
    const active = new Set(['actor:linh']);

    if (data.customer) {
      const key = 'actor:customer';
      active.add(key);
      const customer = entity(key, data.customer);
      customer.group.position.set(data.exit[0], 0, data.exit[1] - .47);
      animate(customer, data.phase === 'glitchPending' ? 'accept' : 'idle', dt,
        data.reduced, data.phase === 'glitchPending');
    }
    const clockDelta = data.motionPaused || data.paused || data.reduced ? 0 : now - receivedAt;
    for (const ghost of data.ghosts) {
      const key = 'actor:' + ghost.key;
      const actor = entity(key, ghost.model);
      active.add(key);
      const [x, z] = data.reduced ? ghost.at : easeGhost(ghost, clockDelta);
      actor.group.position.set(x, 0, z);
      orient(actor.group, ghost.facing, dt, !actor.initialized || data.reduced);
      actor.initialized = true;
      actor.privateMaterials.forEach((material) => {
        material.opacity = material.userData.baseOpacity * ghost.opacity;
      });
      animate(actor, ghost.clip === 'returning' ? 'patrol' : ghost.clip, dt,
        data.reduced, ['alert', 'liberate'].includes(ghost.clip));
    }
    for (const item of data.items) {
      const key = 'item:' + item.key;
      const itemEntry = entity(key, item.model);
      active.add(key);
      itemEntry.removedAt = null;
      itemEntry.group.scale.setScalar(1);
      itemEntry.group.position.set(item.at[0], .05, item.at[1]);
      animate(itemEntry, 'hover_spin', dt, data.reduced);
    }
    const light = vectors[data.lightFacing] ?? vectors.down;
    for (const [cells, model] of [[data.vision, 'ghost_vision'],
      [data.puddles, 'wet_puddle'], [data.light, 'flashlight_beam']]) {
      for (const at of cells) {
        const key = 'effect:' + model + ':' + at.join(',');
        const effect = entity(key, model);
        active.add(key);
        const beam = model === 'flashlight_beam';
        effect.group.position.set(at[0] - (beam ? light[0] * .47 : 0), 0,
          at[1] - (beam ? light[1] * .47 : 0));
        effect.group.rotation.y = yaw[data.lightFacing] ?? 0;
        if (model === 'wet_puddle') animate(effect, 'ripple', dt, data.reduced);
      }
    }
    if (data.returnTarget && request('return_arrow')) {
      const key = 'effect:return_arrow';
      const marker = entity(key, 'return_arrow');
      active.add(key);
      marker.group.position.set(data.returnTarget[0], 0, data.returnTarget[1]);
      animate(marker, 'bob', dt, data.reduced, false, data.reduced ? 0 : null);
    }
    for (const [key, entry] of entities) {
      if (active.has(key)) continue;
      if (hit != null && entry.model.startsWith('ghost0')) continue;
      if (key.startsWith('item:') && !data.reduced && data.phase === oldPhase) {
        entry.removedAt ??= visualTime;
        const t = (visualTime - entry.removedAt) / .24;
        if (t < 1) {
          entry.group.scale.setScalar(Math.max(.015, 1 - t));
          entry.group.position.y = .05 + .24 * t;
          continue;
        }
      }
      discard(entry);
      entities.delete(key);
    }
    oldPhase = data.phase;

    const targetMood = data.haunted ? 1 : data.phase === 'glitchPending' ? .58 : 0;
    mood += (targetMood - mood) * (differentRun || data.reduced ? 1 : 1 - Math.exp(-7 * dt));
    const flicker = data.reduced ? 1 : 1 - (Math.sin(visualTime * 17) > .94 ? .085 : 0);
    ambient.intensity = T.MathUtils.lerp(1.9, 1.09 * flicker, mood);
    ceiling.intensity = T.MathUtils.lerp(.94, .47 * flicker, mood);
    ambient.color.set(0xfff1de).lerp(hauntedAmbient, mood);
    ceiling.color.set(0xffefda).lerp(hauntedCeiling, mood);
    background.set(0x203741).lerp(hauntedBackground, mood);
    // Use the tiled gameplay backdrop in the margins of the third-person view.
    world.background = first ? background : null;
    fog.color.copy(background);
    world.fog = first ? fog : null;
    boardTint.copy(neutral).lerp(haunted, mood);
    for (const batch of staticNodes.children) {
      tint(batch.material, boardTint);
      if (batch.userData.tallShelf) batch.visible = first;
      if (batch.userData.lowShelf) batch.visible = !first;
    }
    roof.visible = first;
    if (first) {
      for (const batch of roof.children) tint(batch.material, boardTint);
      fixtureMaterial.color.set(0xf1ead1).lerp(hauntedAmbient, mood).multiplyScalar(flicker);
    }
    const width = Math.max(1, innerWidth);
    const height = Math.max(1, innerHeight);
    const metrics = renderer.domElement;
    if (metrics.clientWidth !== width || metrics.clientHeight !== height ||
        renderer.userData.needsSize) {
      renderer.userData.needsSize = false;
      renderer.setSize(width, height, false);
    }
    const aspect = width / height;
    if (!first) {
      frameOverhead(data.grid.length, aspect, px, pz, data.orbitYaw, data.orbitPitch, dt,
        differentRun || cameraChanged || data.reduced);
    }
    const angle = yaw[data.player.facing] ?? 0;
    if (aimAngle == null || cameraChanged || data.reduced) {
      aimAngle = angle;
    } else {
      const turn = angle - aimAngle;
      aimAngle += Math.atan2(Math.sin(turn), Math.cos(turn)) * (1 - Math.exp(-19 * dt));
    }
    const eyeY = .68 + (data.reduced || !['walk', 'run'].includes(playerClip)
        ? 0 : Math.sin(visualTime * (playerClip === 'run' ? 20 : 13)) * .008);
    eyes.position.set(px, eyeY, pz);
    eyeAim.set(px + Math.sin(aimAngle) * 2, eyeY - .10, pz + Math.cos(aimAngle) * 2);
    eyes.lookAt(eyeAim);
    eyes.aspect = aspect;
    eyes.updateProjectionMatrix();
    if (first) {
      const torchAngle = data.lightFacing === data.player.facing
        ? aimAngle : (yaw[data.lightFacing] ?? aimAngle);
      torch.position.set(px, eyeY - .08, pz);
      torch.target.position.set(
        px + Math.sin(torchAngle) * 2.5, eyeY - .27, pz + Math.cos(torchAngle) * 2.5,
      );
      torch.intensity = data.haunted && data.light.length ? 15 : 0;
    } else {
      torch.position.set(px, .59, pz);
      torch.target.position.set(px + light[0] * 2.5, .03, pz + light[1] * 2.5);
      torch.intensity = data.light.length ? 10 : 0;
    }
    torch.distance = data.light.length + .6;
    const camera = first ? eyes : overhead;
    placeReturnEdgeArrow(data.returnTarget, camera, width, height, data.minimapCorner);
    renderer.render(world, camera);
    drawnVersion = frameVersion;
    if (drawnRun !== data.run) {
      const presentedRun = data.run;
      drawnRun = presentedRun;
      requestAnimationFrame(() => {
        if (!stopped && frame?.run === presentedRun && drawnRun === presentedRun) {
          send('presented:' + presentedRun);
        }
      });
    }
  }

  function dispose() {
    if (stopped) return;
    stopped = true;
    for (const entry of entities.values()) discard(entry);
    for (const batch of [...staticNodes.children, ...roof.children]) batch.dispose();
    fixtureMaterial.dispose();
    fixtureGeometry.dispose();
    for (const [geometry, material] of Object.values(shelfParts)) {
      geometry.dispose();
      material.dispose();
    }
    const resources = new Set();
    for (const asset of models.values()) {
      asset.root.traverse((node) => {
        if (!node.isMesh) return;
        resources.add(node.geometry);
        resources.add(node.material);
        if (node.material.map) resources.add(node.material.map);
      });
    }
    for (const resource of resources) resource.dispose();
    renderer.dispose();
    renderer.forceContextLoss();
  }

  try {
    renderer = new T.WebGLRenderer({antialias: false, alpha: true, powerPreference: 'high-performance'});
    renderer.setPixelRatio(Math.min(devicePixelRatio || 1, 1.5));
    renderer.userData = {needsSize: true};
    document.body.append(renderer.domElement);
    window.addEventListener('resize', () => { renderer.userData.needsSize = true; });
    renderer.domElement.addEventListener('webglcontextlost', () => {
      if (!stopped) report('WebGL context lost');
    });
    window.mcBoard = {
      register,
      setReturnEdgeIcon(uri) { returnEdgeArrow.src = uri; },
      update(data) {
        if (!data.returnTarget) returnEdgeArrow.style.visibility = 'hidden';
        frame = data;
        receivedAt = performance.now();
        frameVersion++;
      },
      dispose,
    };
    returnEdgeArrow.addEventListener('load', () => { frameVersion++; });
    requestAnimationFrame(render);
    send('ready');
  } catch (error) {
    report(error);
  }
})();
