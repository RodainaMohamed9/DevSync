const { createHash } = require('node:crypto');
const { PlanError, validId } = require('./project_workspace');

const MAX_IMAGE_BYTES = 128 * 1024;
const MAX_BASE64_LENGTH = 4 * Math.ceil(MAX_IMAGE_BYTES / 3);
const MAX_TEXT_LENGTH = 2000;
const validMessageId = value => typeof value === 'string' && /^[a-zA-Z0-9]{20}$/.test(value);
const validDimensions = (w, h) => w > 0 && h > 0 && w <= 2048 && h <= 2048;

function jpegDimensions(bytes) {
  const sof = new Set([0xc0,0xc1,0xc2,0xc3,0xc5,0xc6,0xc7,0xc9,0xca,0xcb,0xcd,0xce,0xcf]);
  let i = 2;
  while (i < bytes.length - 2) {
    if (bytes[i++] !== 0xff) return false;
    while (i < bytes.length && bytes[i] === 0xff) i++;
    const marker = bytes[i++];
    if (marker === 0xd9 || marker === 0xda || marker == null) return false;
    if (marker === 0x01 || (marker >= 0xd0 && marker <= 0xd7)) continue;
    if (i + 2 > bytes.length) return false;
    const length = bytes.readUInt16BE(i);
    if (length < 2 || i + length > bytes.length) return false;
    if (sof.has(marker)) return length >= 8 && validDimensions(bytes.readUInt16BE(i + 5), bytes.readUInt16BE(i + 3));
    i += length;
  }
  return false;
}

function parseMessage(input) {
  if (!input || typeof input !== 'object' || Array.isArray(input) ||
      Object.keys(input).some(key => !['messageId', 'text', 'imageBase64'].includes(key)) ||
      !validMessageId(input.messageId) || typeof input.text !== 'string') {
    throw new PlanError('Invalid chat message.', 400);
  }
  const text = input.text.trim();
  if (text.length > MAX_TEXT_LENGTH) throw new PlanError('Message is too long.', 400);
  const encoded = input.imageBase64;
  let image = null;
  if (encoded != null) {
    if (typeof encoded !== 'string' || !encoded.length || encoded.length > MAX_BASE64_LENGTH ||
        encoded.length % 4 !== 0 || !/^[A-Za-z0-9+/]+={0,2}$/.test(encoded)) {
      throw new PlanError('Choose a JPEG or PNG image up to 128 KB.', 400);
    }
    const bytes = Buffer.from(encoded, 'base64');
    if (bytes.length > MAX_IMAGE_BYTES || bytes.toString('base64') !== encoded) {
      throw new PlanError('Choose a JPEG or PNG image up to 128 KB.', 400);
    }
    const png = bytes.length >= 33 && bytes.subarray(0, 8).equals(Buffer.from([137,80,78,71,13,10,26,10])) &&
      bytes.readUInt32BE(8) === 13 && bytes.toString('ascii', 12, 16) === 'IHDR' &&
      validDimensions(bytes.readUInt32BE(16), bytes.readUInt32BE(20));
    const jpeg = bytes.length >= 4 && bytes[0] === 0xff && bytes[1] === 0xd8 && bytes[2] === 0xff &&
      bytes[bytes.length - 2] === 0xff && bytes[bytes.length - 1] === 0xd9 && jpegDimensions(bytes);
    if (!png && !jpeg) throw new PlanError('Choose a JPEG or PNG image up to 128 KB.', 400);
    // Header/size checks, not full image decoding or malware scanning.
    image = { base64: encoded, contentType: png ? 'image/png' : 'image/jpeg',
      hash: createHash('sha256').update(bytes).digest('hex') };
  }
  if (!text && !image) throw new PlanError('Write a message or attach an image.', 400);
  return { messageId: input.messageId, text, image };
}

async function sendProjectMessage(db, projectId, uid, input, timestamp) {
  if (!validId(projectId) || !validId(uid)) throw new PlanError('Invalid project ID.', 400);
  const { messageId, text, image } = parseMessage(input);
  const project = db.collection('projects').doc(projectId);
  const workspace = db.collection('projectWorkspaces').doc(projectId);
  const message = workspace.collection('messages').doc(messageId);
  const attachment = workspace.collection('chatAttachments').doc(messageId);
  return db.runTransaction(async tx => {
    const p = await tx.get(project);
    const w = await tx.get(workspace);
    if (!p.exists || !w.exists) throw new PlanError('Project chat is unavailable.', 404);
    const room = w.data();
    if (!Array.isArray(room.memberIds) || !room.memberIds.includes(uid)) {
      throw new PlanError('Only project members can use this chat.', 403);
    }
    const existing = await tx.get(message);
    if (existing.exists) {
      const old = existing.data();
      if (old.senderId !== uid || old.text !== text || (old.imageHash || null) !== (image?.hash || null)) {
        throw new PlanError('Message ID already exists.', 409);
      }
      return { ok: true, messageId }; // Safe retry of the same submission.
    }
    if (p.data().status !== 'open') throw new PlanError('This project is closed.', 409);
    const member = Array.isArray(room.members) ? room.members.find(item => item?.uid === uid) : null;
    const senderName = String(member?.name || 'Member').slice(0, 150);
    const createdAt = timestamp();
    tx.create(message, { senderId: uid, senderName, text, hasImage: !!image,
      ...(image ? { imageHash: image.hash } : {}), readBy: [uid], createdAt });
    if (image) tx.create(attachment, { base64: image.base64, contentType: image.contentType, createdAt });
    // Serialize message creation with workspace deletion without changing plan revision.
    tx.update(workspace, { chatUpdatedAt: createdAt });
    return { ok: true, messageId };
  });
}

module.exports = { parseMessage, sendProjectMessage, MAX_IMAGE_BYTES, MAX_TEXT_LENGTH };
