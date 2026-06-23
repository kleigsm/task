import { User } from './Models'
import { MOCK_USERS } from './MockData'

export class UserManager {
  private static instance: UserManager | null = null
  currentUser: User | null = null
  isLoggedIn: boolean = false

  onProfilePage: object | null = null
  onDetailPage: object | null = null
  onFeedPage: object | null = null

  followedIds: Set<string> = new Set()
  likedPostIds: Set<string> = new Set()
  collectedPostIds: Set<string> = new Set()

  static getInstance(): UserManager {
    if (!UserManager.instance) UserManager.instance = new UserManager()
    return UserManager.instance
  }

  login(phone: string, nickname: string): void {
    let uid = 'u' + phone.substring(0, 8)
    this.followedIds = new Set(); this.likedPostIds = new Set(); this.collectedPostIds = new Set()
    let u = MOCK_USERS.find((x: User) => x.id === uid)
    if (!u) { u = new User(); u.id = uid; u.username = 'user_' + phone.substring(0, 6); u.displayName = nickname || '新用户'; u.bio = 'VBDog社区成员'; u.followers = 0; u.following = 0; u.level = 1; MOCK_USERS.push(u) }
    this.currentUser = u; this.isLoggedIn = true
    this.notifyProfilePage()
  }

  logout(): void {
    this.currentUser = null; this.isLoggedIn = false
    this.followedIds = new Set(); this.likedPostIds = new Set(); this.collectedPostIds = new Set()
  }

  saveProfile(name: string, bio: string, avatar: string): void {
    if (this.currentUser) { this.currentUser.displayName = name; this.currentUser.bio = bio; this.currentUser.avatar = avatar }
    this.notifyProfilePage()
  }

  getCurrentUser(): User { return this.currentUser || MOCK_USERS[0] }

  get followingCount(): number { return this.followedIds.size }
  get followerCount(): number { return this.currentUser?.followers || 0 }
  getLikeCount(_uid: string): number { return this.likedPostIds.size }
  addLike(_uid: string): void {}

  notifyProfilePage(): void {
    let pf = this.onProfilePage as Record<string, Function> | null
    if (pf && typeof pf['refresh'] === 'function') pf['refresh']()
    let dp = this.onDetailPage as Record<string, Function> | null
    if (dp && typeof dp['onProfileChanged'] === 'function') dp['onProfileChanged']()
  }

  notifyPages(): void { this.notifyProfilePage() }

  followUser(uid: string): void {
    this.followedIds.add(uid)
    let t = MOCK_USERS.find((u: User) => u.id === uid)
    if (t) t.followers++
    this.notifyProfilePage()
  }
  unfollowUser(uid: string): void {
    this.followedIds.delete(uid)
    let t = MOCK_USERS.find((u: User) => u.id === uid)
    if (t && t.followers > 0) t.followers--
    this.notifyProfilePage()
  }
  isUserFollowed(uid: string): boolean { return this.followedIds.has(uid) }
  saveSets(): void { /* no-op without DataStore */ }
}
