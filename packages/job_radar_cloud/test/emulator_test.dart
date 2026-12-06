@Tags(['emulator'])
library;

import 'package:dio/dio.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';
import 'package:job_radar_core/job_radar_core.dart';
import 'package:test/test.dart';

const projectId = 'demo-job-radar';
const firestoreHost = 'localhost:8080';
const authHost = 'localhost:9099';

FirestoreClient firestoreAs(String? token) {
  return FirestoreClient(
    Dio(),
    projectId: projectId,
    emulatorHost: firestoreHost,
    tokenProvider: () async => token,
  );
}

Matcher failsWith(int status) => throwsA(
  isA<FirestoreFailure>().having((e) => e.statusCode, 'statusCode', status),
);

void main() {
  final auth = FirebaseAuthClient(
    Dio(),
    apiKey: 'demo-key',
    emulatorHost: authHost,
  );
  final admin = firestoreAs('owner');

  setUp(() async {
    await Dio().delete<void>(
      'http://$firestoreHost/emulator/v1/projects/$projectId/databases/(default)/documents',
    );
    await Dio().delete<void>(
      'http://$authHost/emulator/v1/projects/$projectId/accounts',
    );
  });

  test(
    'given the auth emulator '
    'when signing up, in and refreshing '
    'then returns sessions and readable failures',
    () async {
      final created = await auth.signUp('ana@example.com', 'secret123');
      final signedIn = await auth.signIn('ana@example.com', 'secret123');
      final refreshed = await auth.refresh(signedIn);

      expect(signedIn.uid, created.uid);
      expect(refreshed.uid, created.uid);
      expect(refreshed.email, 'ana@example.com');
      expect(refreshed.idToken, isNotEmpty);

      await expectLater(
        auth.signIn('ana@example.com', 'wrong-password'),
        throwsA(
          isA<FirebaseAuthFailure>().having(
            (e) => e.isInvalidCredentials,
            'invalid credentials',
            isTrue,
          ),
        ),
      );
      await expectLater(
        auth.signUp('ana@example.com', 'secret123'),
        throwsA(
          isA<FirebaseAuthFailure>().having(
            (e) => e.isEmailInUse,
            'in use',
            isTrue,
          ),
        ),
      );
      await expectLater(
        auth.signUp('bia@example.com', '123'),
        throwsA(
          isA<FirebaseAuthFailure>().having(
            (e) => e.isWeakPassword,
            'weak',
            isTrue,
          ),
        ),
      );
    },
  );

  test(
    'given a guest '
    'when they save a job and then create an account '
    'then keep the same uid and their data, and can sign in with the email',
    () async {
      final guest = await auth.signInAnonymously();
      expect(guest.isAnonymous, isTrue);

      final record = TrackedJobRecord(
        job: const JobEntity(
          id: 'remotive:9',
          source: JobSourceEnum.remotive,
          title: 'Flutter Developer',
          company: 'Acme',
          location: '',
          url: 'https://example.com/9',
          publishedAt: null,
          description: '',
        ),
        savedAt: DateTime.utc(2026, 12, 6),
      );
      await firestoreAs(guest.idToken).set(
        CloudPaths.trackedJob(guest.uid, record.job.id),
        record.toFields(),
      );
      expect(await firestoreAs(guest.idToken).list(CloudPaths.jobs), isEmpty);

      final linked = await auth.linkEmailPassword(
        guest,
        'guest@example.com',
        'secret123',
      );
      final signedIn = await auth.signIn('guest@example.com', 'secret123');

      expect(linked.uid, guest.uid);
      expect(linked.isAnonymous, isFalse);
      expect(signedIn.uid, guest.uid);
      expect(
        await firestoreAs(signedIn.idToken).list(CloudPaths.tracked(guest.uid)),
        hasLength(1),
      );

      final other = await auth.signInAnonymously();
      await expectLater(
        auth.linkEmailPassword(other, 'guest@example.com', 'secret123'),
        throwsA(
          isA<FirebaseAuthFailure>().having(
            (e) => e.isEmailInUse,
            'in use',
            isTrue,
          ),
        ),
      );
    },
  );

  test(
    'given jobs written by the collector '
    'when a signed-in user and a stranger read them '
    'then only the user can, and nobody can write jobs',
    () async {
      final user = await auth.signUp('ana@example.com', 'secret123');
      final job = RadarJob(
        job: JobEntity(
          id: 'remotive:1',
          source: JobSourceEnum.remotive,
          title: 'Flutter Developer',
          company: 'Acme',
          location: 'Remote',
          url: 'https://example.com/1',
          publishedAt: DateTime.utc(2026, 12, 1),
          description: 'Flutter',
        ),
        firstSeenAt: DateTime.utc(2026, 12, 5),
        lastSeenAt: DateTime.utc(2026, 12, 5),
        isActive: true,
      );

      await admin.commit([
        FirestoreWrite.update(CloudPaths.job(job.job.id), job.toFields()),
        FirestoreWrite.update(CloudPaths.job('remotive:2'), {
          ...job.toFields(),
          'id': 'remotive:2',
          'isActive': false,
        }),
      ]);

      final asUser = firestoreAs(user.idToken);
      final active = await asUser.whereEqual(CloudPaths.jobs, 'isActive', true);

      expect(active.map((e) => RadarJob.fromFields(e.data).job.id), [
        'remotive:1',
      ]);
      expect(await asUser.list(CloudPaths.jobs), hasLength(2));
      await expectLater(
        firestoreAs(null).list(CloudPaths.jobs),
        failsWith(403),
      );
      await expectLater(
        asUser.set(CloudPaths.job('x'), {'title': 'fake'}),
        failsWith(403),
      );
    },
  );

  test(
    'given two users '
    'when they track jobs '
    'then each one reads and writes only their own',
    () async {
      final ana = await auth.signUp('ana@example.com', 'secret123');
      final bia = await auth.signUp('bia@example.com', 'secret123');
      final record = TrackedJobRecord(
        job: const JobEntity(
          id: 'manual:1',
          source: JobSourceEnum.manual,
          title: 'Flutter Developer',
          company: 'Found on LinkedIn',
          location: '',
          url: 'https://www.linkedin.com/jobs/view/1',
          publishedAt: null,
          description: '',
        ),
        appliedAt: DateTime.utc(2026, 12, 4),
      );

      final asAna = firestoreAs(ana.idToken);
      await asAna.set(
        CloudPaths.trackedJob(ana.uid, record.job.id),
        record.toFields(),
      );

      final tracked = await asAna.list(CloudPaths.tracked(ana.uid));
      expect(
        TrackedJobRecord.fromFields(tracked.single.data).appliedAt,
        DateTime.utc(2026, 12, 4),
      );

      final asBia = firestoreAs(bia.idToken);
      await expectLater(
        asBia.list(CloudPaths.tracked(ana.uid)),
        failsWith(403),
      );
      await expectLater(
        asBia.set(CloudPaths.trackedJob(ana.uid, 'x'), record.toFields()),
        failsWith(403),
      );

      await asAna.delete(CloudPaths.trackedJob(ana.uid, record.job.id));
      expect(await asAna.list(CloudPaths.tracked(ana.uid)), isEmpty);
    },
  );

  test(
    'given an owner and a friend '
    'when they pause or request a check '
    'then only the owner can, and only those two fields',
    () async {
      final owner = await auth.signUp('owner@example.com', 'secret123');
      final friend = await auth.signUp('friend@example.com', 'secret123');
      await admin.set(CloudPaths.owner(owner.uid), {'note': 'radar owner'});
      await admin.set(
        CloudPaths.radarState,
        RadarState(lastRunAt: DateTime.utc(2026, 12, 5)).toFields(),
      );

      final asOwner = firestoreAs(owner.idToken);
      final asFriend = firestoreAs(friend.idToken);

      expect(await asOwner.get(CloudPaths.owner(owner.uid)), isNotNull);
      expect(await asFriend.get(CloudPaths.owner(friend.uid)), isNull);

      await asOwner.set(
        CloudPaths.radarState,
        {'isPaused': true},
        mask: RadarState.pauseFields,
      );
      await asOwner.set(
        CloudPaths.radarState,
        {'runRequestedAt': DateTime.utc(2026, 12, 6)},
        mask: RadarState.requestFields,
      );

      final state = RadarState.fromFields(
        (await asFriend.get(CloudPaths.radarState))!.data,
      );
      expect(state.isPaused, isTrue);
      expect(state.hasPendingRequest, isTrue);
      expect(state.lastRunAt, DateTime.utc(2026, 12, 5));

      await expectLater(
        asFriend.set(
          CloudPaths.radarState,
          {'isPaused': false},
          mask: RadarState.pauseFields,
        ),
        failsWith(403),
      );
      await expectLater(
        asOwner.set(
          CloudPaths.radarState,
          {'lastRunAt': DateTime.utc(2020)},
          mask: const ['lastRunAt'],
        ),
        failsWith(403),
      );
    },
  );
}
