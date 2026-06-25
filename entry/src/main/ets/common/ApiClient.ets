import webSocket from '@ohos.net.webSocket';
import { BusinessError } from '@kit.BasicServicesKit';

export interface ApiMessage {
  type: string
  payload: Record<string, Object>
}

export class ApiClient {
  private static inst: ApiClient | null = null
  private ws: webSocket.WebSocket | null = null
  private connected: boolean = false
  private callbacks: Array<(type: string, data: Record<string, Object>) => void> = []
  private url: string = ''
  private token: string = ''

  static get(): ApiClient {
    if (!ApiClient.inst) ApiClient.inst = new ApiClient()
    return ApiClient.inst
  }

  isConnected(): boolean { return this.connected }

  /** Generic send — used by OfflineQueue for deferred operations */
  send(type: string, payload: Record<string, Object>): void {
    let msg: ApiMessage = { type: type, payload: payload } as ApiMessage
    let data: string = JSON.stringify(msg)
    if (this.ws && this.connected) {
      this.ws.send(data, (err: BusinessError) => { if (err) console.error('[Api] send error') })
    } else {
      // Queue for reconnect
      let self = this
      setTimeout(() => { self.send(type, payload) }, 500)
    }
  }

  connect(url: string, token: string): void {
    // If same URL and token, skip reconnect
    if (this.connected && this.url === url && this.token === token) return
    if (this.ws) { try { this.ws.close({ code: 1000, reason: 'reconnect' }) } catch (_e) {}; this.ws = null; this.connected = false }
    this.url = url; this.token = token
    try {
      this.ws = webSocket.createWebSocket()
      this.ws.on('open', () => { this.connected = true; console.info('[Api] Connected') })
      this.ws.on('message', (err: BusinessError, value: string | ArrayBuffer) => {
        if (err) return
        try {
          let msg: ApiMessage = JSON.parse(typeof value === 'string' ? value : '') as ApiMessage
          for (let cb of this.callbacks) { cb(msg.type, msg.payload) }
        } catch (e) { console.error('[Api] Parse') }
      })
      this.ws.on('close', () => { this.connected = false })
      this.ws.on('error', (err: BusinessError) => { this.connected = false })
      let connectUrl: string = url
      let sep: string = url.includes('?') ? '&' : '?'
      connectUrl = url + sep + 'token=' + token
      this.ws.connect(connectUrl, (err: BusinessError) => {
        if (err) console.error('[Api] Connect fail: ' + err.message)
      })
    } catch (e) { console.error('[Api] Error') }
  }

  disconnect(): void { if (this.ws) { this.ws.close({ code: 1000, reason: '' }); this.ws = null; this.connected = false } }

  onMessage(cb: (type: string, data: Record<string, Object>) => void): void { this.callbacks.push(cb) }

  // ── Post API ──
  fetchPosts(category: string): void { this._send('post:list', 'category', category) }
  fetchPost(postId: string): void { this._send('post:detail', 'postId', postId) }
  createPost(postId: string, userId: string, title: string, content: string, promptText: string, category: string, tags: string[], targetModel: string): void {
    let p: Record<string, Object> = {} as Record<string, Object>
    p['postId'] = postId; p['userId'] = userId; p['title'] = title; p['content'] = content; p['promptText'] = promptText
    p['category'] = category; p['tags'] = tags; p['targetModel'] = targetModel
    this._sendObj('post:create', p)
  }
  toggleLike(postId: string, userId: string, authorId: string): void {
    let p: Record<string, Object> = {} as Record<string, Object>
    p['postId'] = postId; p['userId'] = userId; p['authorId'] = authorId
    this._sendObj('post:like', p)
  }
  toggleCollect(postId: string, userId: string): void {
    let p: Record<string, Object> = {} as Record<string, Object>
    p['postId'] = postId; p['userId'] = userId
    this._sendObj('post:collect', p)
  }
  addComment(postId: string, userId: string, content: string, authorId: string, replyTo: string): void {
    let p: Record<string, Object> = {} as Record<string, Object>
    p['postId'] = postId; p['userId'] = userId; p['content'] = content; p['authorId'] = authorId; p['replyTo'] = replyTo
    this._sendObj('post:comment', p)
  }
  login(phone: string, nickname: string): void {
    let p: Record<string, Object> = {} as Record<string, Object>
    p['phone'] = phone; p['nickname'] = nickname
    this._sendObj('user:login', p)
  }
  deletePost(postId: string, userId: string): void {
    let p: Record<string, Object> = {} as Record<string, Object>
    p['postId'] = postId; p['userId'] = userId
    this._sendObj('post:delete', p)
  }
  fetchMyLikes(userId: string): void { this._send('user:likes', 'userId', userId) }
  fetchMyCollects(userId: string): void { this._send('user:collects', 'userId', userId) }
  fetchMyFollows(userId: string): void { this._send('user:follows', 'userId', userId) }
  fetchProfile(userId: string): void { this._send('user:profile', 'userId', userId) }
  fetchNotifications(userId: string): void { this._send('user:notifications', 'userId', userId) }
  toggleFollow(userId: string, myId: string): void {
    let p: Record<string, Object> = {} as Record<string, Object>
    p['userId'] = userId; p['myId'] = myId
    this._sendObj('user:follow', p)
  }
  updateProfile(userId: string, displayName: string, bio: string, avatar: string): void {
    let p: Record<string, Object> = {} as Record<string, Object>
    p['userId'] = userId; p['displayName'] = displayName; p['bio'] = bio; p['avatar'] = avatar
    this._sendObj('user:update_profile', p)
  }
  sendMessage(fromUserId: string, toUserId: string, content: string): void {
    let p: Record<string, Object> = {} as Record<string, Object>
    p['fromUserId'] = fromUserId; p['toUserId'] = toUserId; p['content'] = content
    this._sendObj('msg:send', p)
  }
  fetchConversations(userId: string): void { this._send('msg:conversations', 'userId', userId) }
  fetchMessages(userId: string, otherId: string): void {
    let p: Record<string, Object> = {} as Record<string, Object>
    p['userId'] = userId; p['otherId'] = otherId
    this._sendObj('msg:messages', p)
  }

  private _send(type: string, key: string, val: string): void {
    let p: Record<string, Object> = {} as Record<string, Object>
    p[key] = val
    this._sendObj(type, p)
  }
  private _sendObj(type: string, payload: Record<string, Object>): void {
    let msg: ApiMessage = { type: type, payload: payload } as ApiMessage
    let data: string = JSON.stringify(msg)
    if (this.ws && this.connected) {
      this.ws.send(data, (err: BusinessError) => { if (err) console.error('[Api] Send') })
    } else {
      setTimeout(() => { this._sendObj(type, payload) }, 500)
    }
  }
}

export const api: ApiClient = ApiClient.get()
