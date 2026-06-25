import { User } from './Models'
import { MOCK_USERS } from './MockData'
import { api } from './ApiClient'
import { preferences } from '@kit.ArkData'

const PREF = 'vbdog'

export class UserManager {
  private static inst: UserManager | null = null
  private prefs: preferences.Preferences | null = null
  currentUser: User | null = null
  isLoggedIn: boolean = false
  isAdmin: boolean = false

  onProfilePage: object | null = null
  onDetailPage: object | null = null
  onFeedPage: object | null = null

  followedIds: Set<string> = new Set()
  likedPostIds: Set<string> = new Set()
  collectedPostIds: Set<string> = new Set()
  // Track followers for each user: userId → Set of follower IDs
  followersOf: Map<string, Set<string>> = new Map()

  static getInstance(): UserManager {
    if (!UserManager.inst) UserManager.inst = new UserManager()
    return UserManager.inst
  }

  async init(ctx: Context): Promise<void> {
    this.prefs = await preferences.getPreferences(ctx, PREF)
    let uid = await this.prefs.get('last', '') as string
    if (uid) {
      let u = MOCK_USERS.find((x: User) => x.id === uid)
      if (!u) { u = new User(); u.id = uid; u.username = 'user'; u.displayName = '用户'; u.bio = ''; u.followers = 0; u.following = 0; u.level = 1; MOCK_USERS.push(u) }
      // Restore profile
      let n = await this.prefs!.get(uid + '_name', '') as string; if (n) u.displayName = n
      let b = await this.prefs!.get(uid + '_bio', '') as string; if (b) u.bio = b
      let a = await this.prefs!.get(uid + '_av', '') as string; if (a) u.avatar = a
      this.currentUser = u; this.isLoggedIn = true
      await this.loadSets(uid)
    }
  }

  private key(uid: string, t: string): string { return uid + '_' + t }
  private setToStr(s: Set<string>): string { let a: string[] = []; s.forEach((v: string) => { a.push(v) }); return JSON.stringify(a) }
  private strToSet(str: string): Set<string> { try { return new Set(JSON.parse(str) as string[]) } catch (e) { return new Set() } }

  private async loadSets(uid: string): Promise<void> {
    if (!this.prefs) return
    let f = await this.prefs.get(this.key(uid, 'f'), '') as string; if (f) this.followedIds = this.strToSet(f)
    let l = await this.prefs.get(this.key(uid, 'l'), '') as string; if (l) this.likedPostIds = this.strToSet(l)
    let c = await this.prefs.get(this.key(uid, 'c'), '') as string; if (c) this.collectedPostIds = this.strToSet(c)
  }

  async saveSets(): Promise<void> {
    if (!this.prefs || !this.currentUser) return
    let uid = this.currentUser.id
    await this.prefs.put(this.key(uid, 'f'), this.setToStr(this.followedIds))
    await this.prefs.put(this.key(uid, 'l'), this.setToStr(this.likedPostIds))
    await this.prefs.put(this.key(uid, 'c'), this.setToStr(this.collectedPostIds))
    await this.prefs.put('last', uid)
    await this.prefs.flush()
  }

  async login(phone: string, nickname: string): Promise<void> {
    let uid = 'u' + phone.substring(0, 8)
    this.followedIds = new Set(); this.likedPostIds = new Set(); this.collectedPostIds = new Set()
    let u = MOCK_USERS.find((x: User) => x.id === uid)
    if (!u) { u = new User(); u.id = uid; u.username = 'user_' + phone.substring(0, 6); u.displayName = nickname || '新用户'; u.bio = 'VBDog社区成员'; u.followers = 0; u.following = 0; u.level = 1; MOCK_USERS.push(u) }
    // Restore saved profile if exists
    if (this.prefs) {
      let sn = await this.prefs.get(uid + '_name', '') as string; if (sn) u.displayName = sn
      let sb = await this.prefs.get(uid + '_bio', '') as string; if (sb) u.bio = sb
      let sa = await this.prefs.get(uid + '_av', '') as string; if (sa) u.avatar = sa
    }
    this.currentUser = u; this.isLoggedIn = true
    // Admin check — strip spaces and dashes from phone
    let cleanPhone = phone.replace(/[\s\-]/g, '')
    if (cleanPhone === '00000000000') { this.isAdmin = true; u.displayName = '管理员'; u.level = 99 }
    else { this.isAdmin = false }
    // Fetch from Bridge FIRST (primary source), then fall back to local cache
    if (api.isConnected()) {
      api.fetchMyLikes(uid)
      api.fetchMyCollects(uid)
      api.fetchMyFollows(uid)
    } else if (this.prefs) {
      this.loadSets(uid) // Only use local cache if bridge not available
    }
    this.notifyProfilePage()
  }

  logout(): void {
    this.currentUser = null; this.isLoggedIn = false; this.isAdmin = false
    this.followedIds = new Set(); this.likedPostIds = new Set(); this.collectedPostIds = new Set()
  }

  saveProfile(name: string, bio: string, avatar: string): void {
    if (this.currentUser) { this.currentUser.displayName = name; this.currentUser.bio = bio; this.currentUser.avatar = avatar }
    if (this.prefs && this.currentUser) {
      let uid = this.currentUser.id
      this.prefs.put(uid + '_name', name)
      this.prefs.put(uid + '_bio', bio)
      this.prefs.put(uid + '_av', avatar)
      this.prefs.flush()
    }
    this.notifyProfilePage()
  }

  getCurrentUser(): User { return this.currentUser || MOCK_USERS[0] }
  get followingCount(): number { return this.followedIds.size }
  get followerCount(): number { return this.currentUser?.followers || 0 }
  getLikeCount(_u: string): number { return this.likedPostIds.size }
  addLike(_u: string): void {}

  notifyProfilePage(): void {
    let pf = this.onProfilePage as Record<string, Function> | null
    if (pf && typeof pf['refresh'] === 'function') pf['refresh']()
    let dp = this.onDetailPage as Record<string, Function> | null
    if (dp && typeof dp['onProfileChanged'] === 'function') dp['onProfileChanged']()
  }
  notifyPages(): void { this.notifyProfilePage() }

  followUser(uid: string): void {
    this.followedIds.add(uid)
    // Track who follows whom: add current user to target's follower list
    if (this.currentUser) {
      let myId = this.currentUser.id
      if (!this.followersOf.has(uid)) this.followersOf.set(uid, new Set())
      this.followersOf.get(uid)!.add(myId)
    }
    let t = MOCK_USERS.find((u: User) => u.id === uid)
    if (t) t.followers++
    this.notifyProfilePage(); this.saveSets()
  }
  unfollowUser(uid: string): void {
    this.followedIds.delete(uid)
    if (this.currentUser) {
      let myId = this.currentUser.id
      let set = this.followersOf.get(uid)
      if (set) set.delete(myId)
    }
    let t = MOCK_USERS.find((u: User) => u.id === uid)
    if (t && t.followers > 0) t.followers--
    this.notifyProfilePage(); this.saveSets()
  }
  // Get follower IDs for a specific user
  getFollowerIds(uid: string): Set<string> {
    return this.followersOf.get(uid) || new Set()
  }
  isUserFollowed(uid: string): boolean { return this.followedIds.has(uid) }
}
