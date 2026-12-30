/**
 * @module usecase/delete-stream
 * @description 歌枠を、セトリ・開始時刻・歌唱回数ごと削除する UseCase。
 * 枠番号は詰めない（開始時刻は枠番号で紐づいており、詰めると他の枠とずれるため）。
 */

import { NotFoundError } from '../../docs/src/domain/error/not-found-error.js';

/**
 * @param {import('./add-stream.js').AddStreamDeps} deps
 * @param {{ streamId: number|string }} input
 * @returns {Promise<{ ok: true, streamId: number, songCount: number, timestampCount: number }>}
 */
export async function deleteStream(deps, input) {
  const stream = await deps.streams.findById(Number(input.streamId));
  if (!stream) throw new NotFoundError('stream not found');

  const allChannels = await deps.channels.findAll();
  const channel = allChannels.find((c) => c.id === stream.channel_id);
  if (!channel) throw new NotFoundError('channel not found for stream');

  const { songCount, timestampCount } = await deps.streams.deleteWithSetlist(
    stream,
    channel.code,
    deps.clock.now().toISOString(),
  );
  return { ok: true, streamId: stream.id, songCount, timestampCount };
}
