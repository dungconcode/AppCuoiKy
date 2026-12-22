import {
  AnimationMixer, BoxGeometry, Color, DirectionalLight, Fog, Group, HemisphereLight,
  InstancedMesh, LoopOnce, LoopRepeat, MathUtils, Matrix4, MeshBasicMaterial, MeshLambertMaterial,
  Object3D, OrthographicCamera, PerspectiveCamera, Scene, SpotLight, Vector3,
  WebGLRenderer,
} from 'three';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
import { clone as cloneSkeleton } from 'three/addons/utils/SkeletonUtils.js';

globalThis.MidnightThree = {
  AnimationMixer, BoxGeometry, Color, DirectionalLight, Fog, Group, HemisphereLight,
  InstancedMesh, LoopOnce, LoopRepeat, MathUtils, Matrix4, MeshBasicMaterial, MeshLambertMaterial,
  Object3D, OrthographicCamera, PerspectiveCamera, Scene, SpotLight, Vector3,
  WebGLRenderer, GLTFLoader, cloneSkeleton,
};
