import webSocket from '@ohos.net.webSocket';
import { BusinessError } from '@kit.BasicServicesKit';
import { Post, User, VNotification, Comment } from './Models';

type MsgCallback = (type: string, data: Record<string, Object>) => void;

class ApiClient {
  private static inst: ApiClient | null = null
  private ws: webSocket.WebSocket | null = null
  private connected: boolean = false
  private callbacks: MsgCallback[] = []
  private pending: Array<{ type: string; payload: Record<string, Object> }> = []
  private url: string = ''
  private token: string = ''

  static get(): ApiClient {
    if (!ApiClient.inst) ApiClient.inst = new ApiClient()
    return ApiClient.inst
  }

  isConnected(): boolean { return this.connected }

  connect(url: string, token: string): void {
    this.url = url; this.token = token
    try {
      this.ws = webSocket.createWebSocket()
      this.ws.on('open', () => { this.connected = true; this.flushPending(); console.info('[ApiClient] Connected') })
      this.ws.on('message', (err: BusinessError, value: string | ArrayBuffer) => {
        if (err) return
        try {
          let msg = JSON.parse(typeof value === 'string' ? value : '')
          for (let cb of this.callbacks) { cb(msg.type, msg.payload) }
        } catch (e) { console.error('[ApiClient] Parse error:', e) }
      })
      this.ws.on('close', () => { this.connected = false; console.info('[ApiClient] Closed') })
      this.ws.on('error', (err: BusinessError) => { this.connected = false; console.error('[ApiClient] Error:', err.message) })
      let sep = url.includes('?') ? '&' : '?'
      this.ws.connect(url + sep + 'token=' + token, (err: BusinessError) => {
        if (err) console.error('[ApiClient] Connect failed:', err.message)
      })
    } catch (e) { console.error('[ApiClient] Create error:', e) }
  }

  disconnect(): void { if (this.ws) { this.ws.close({ code: 1000, reason: 'done' }); this.ws = null; this.connected = false } }

  onMessage(cb: MsgCallback): void { this.callbacks.push(cb) }

  private send(type: string, payload: Record<string, Object>): void {
    let data = JSON.stringify({ type, payload })
    if (this.ws && this.connected) {
      this.ws.send(data, (err: BusinessError) => { if (err) console.error('[ApiClient] Send error:', err.message) })
    } else {
      this.pending.push({ type, payload })
    }
  }

  private flushPending(): void {
    for (let p of this.pending) { this.send(p.type, p.payload) }
    this.pending = []
  }

  // ── Post API ──
  fetchPosts(category: string = 'all'): void { this.send('post:list', { category }) }
  fetchPost(postId: string): void { this.send('post:detail', { postId }) }
  createPost(userId: string, title: string, content: string, promptText: string, category: string, tags: string[], targetModel: string): void {
    this.send('post:create', { userId, title, content, promptText, category, tags, targetModel })
  }
  toggleLike(postId: string, userId: string, authorId: string): void { this.send('post:like', { postId, userId, authorId }) }
  toggleCollect(postId: string, userId: string): void { this.send('post:collect', { postId, userId }) }
  addComment(postId: string, userId: string, content: string, authorId: string, replyTo: string): void {
    this.send('post:comment', { postId, userId, content, authorId, replyTo })
  }
  login(phone: string, nickname: string): void { this.send('user:login', { phone, nickname }) }
  fetchProfile(userId: string): void { this.send('user:profile', { userId }) }
  fetchNotifications(userId: string): void { this.send('user:notifications', { userId }) }
}

export const api = ApiClient.get()
