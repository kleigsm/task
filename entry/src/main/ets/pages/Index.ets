import { C_PRIMARY, C_BG, C_TEXT2, C_TEXT3, C_CARD, C_BORDER, S_XS, S_SM, R_MD, F_CAPT, ANIM_DURATION_NORMAL } from '../common/Constants'
import { FeedPage } from './FeedPage'
import { SearchPage } from './SearchPage'
import { CreatePage } from './CreatePage'
import { NotificationsPage } from './NotificationsPage'
import { ProfilePage } from './ProfilePage'
import { Post } from '../common/Models'
import { MOCK_POSTS } from '../common/MockData'
import { UserManager } from '../common/UserManager'
import { api } from '../common/ApiClient'
import { OfflineQueue } from '../common/OfflineQueue'
import router from '@ohos.router'
import { preferences } from '@kit.ArkData'

interface TabItem { idx: number; title: string; icon: string; badge: number }

@Entry @Component struct Index {
  @State tab: number = 0
  @State unread: number = 0
  @State connected: boolean = false
  private userMgr: UserManager = UserManager.getInstance()

  aboutToAppear(): void {
    // Quick connect attempt first (dev mode / no token)
    api.connect('ws://127.0.0.1:3000', '')
    // Check connection status periodically
    let self = this
    setInterval(() => { self.connected = api.isConnected() }, 2000)

    api.onMessage((type: string, data: Record<string, Object>) => {
      // Sync user's likes/collects/follows from Bridge
      if (type === 'user:likes' && data['postIds']) {
        let ids = data['postIds'] as string[]
        ids.forEach((id: string) => { this.userMgr.likedPostIds.add(id) })
        this.userMgr.notifyProfilePage(); this.userMgr.saveSets()
      }
      if (type === 'user:collects' && data['postIds']) {
        let ids = data['postIds'] as string[]
        ids.forEach((id: string) => { this.userMgr.collectedPostIds.add(id) })
        this.userMgr.notifyProfilePage(); this.userMgr.saveSets()
      }
      if (type === 'user:follows' && data['followingIds']) {
        let ids = data['followingIds'] as string[]
        ids.forEach((id: string) => { this.userMgr.followedIds.add(id) })
        this.userMgr.notifyProfilePage(); this.userMgr.saveSets()
      }
      if (type === 'post:list' && data['posts']) {
        let list = data['posts'] as Post[]
        for (let bp of list) {
          let ex = MOCK_POSTS.findIndex((p: Post) => p.id === bp.id)
          if (ex > -1) { MOCK_POSTS[ex] = bp } else { MOCK_POSTS.unshift(bp) }
        }
      }
    })
    setTimeout(() => { if (api.isConnected()) api.fetchPosts('all') }, 1000)

    let ctx = this.getUIContext().getHostContext()
    if (ctx) {
      // Read token from Agent's shared preferences, then connect
      try {
        preferences.getPreferences(ctx, 'coderemote_settings').then(p => {
          p.get('auth_token', '').then((v: preferences.ValueType) => {
            api.connect('ws://127.0.0.1:3000', v as string)
          })
        })
      } catch (_e) {
        api.connect('ws://127.0.0.1:3000', '')
      }
      // Init offline queue & auto-flush when connected
      OfflineQueue.getInstance().init(ctx)
      // Check connection and flush queue periodically
      let self = this
      setInterval(() => {
        if (api.isConnected() && OfflineQueue.getInstance().getQueuedCount() > 0) {
          OfflineQueue.getInstance().flush()
        }
      }, 5000)

      this.userMgr.init(ctx).then(() => {
        if (!this.userMgr.isLoggedIn) {
          setTimeout(() => { router.pushUrl({ url: 'pages/LoginPage' }) }, 300)
        }
      })
    } else if (!this.userMgr.isLoggedIn) {
      setTimeout(() => { router.pushUrl({ url: 'pages/LoginPage' }) }, 300)
    }
  }
  private tabs: TabItem[] = [
    { idx: 0, title: '发现', icon: '🐕', badge: 0 },
    { idx: 1, title: '搜索', icon: '🔍', badge: 0 },
    { idx: 2, title: '发布', icon: '＋', badge: 0 },
    { idx: 3, title: '动态', icon: '💬', badge: this.unread },
    { idx: 4, title: '我的', icon: '👤', badge: 0 },
  ]

  @Builder makeTab(t: TabItem) {
    Column() {
      if (t.idx === 2) {
        Column() {
          Text('＋').fontSize(26).fontColor('#FFFFFF').fontWeight(FontWeight.Bold)
        }
        .width(42).height(42).borderRadius(21).backgroundColor(C_PRIMARY).justifyContent(FlexAlign.Center)
        .shadow({ radius: 6, color: C_PRIMARY + '60', offsetY: 2 })
      } else {
        Text(t.icon).fontSize(20)
      }
      Stack() {
        if (t.idx === 3 && this.unread > 0) {
          Text(this.unread.toString()).fontSize(9).fontColor('#FFFFFF')
            .backgroundColor('#FF4757').borderRadius(8).padding({ left: 4, right: 4, top: 1, bottom: 1 })
            .position({ x: 12, y: -4 })
        }
      }
      if (t.idx !== 2) {
        Text(t.title).fontSize(9).fontColor(this.tab === t.idx ? C_PRIMARY : C_TEXT3)
          .fontWeight(this.tab === t.idx ? FontWeight.Bold : FontWeight.Normal).margin({ top: 2 })
      }
    }
    .layoutWeight(1).height(54).justifyContent(FlexAlign.Center)
    .onClick(() => { this.tab = t.idx })
  }

  build() {
    Column() {
      if (!this.connected) {
        Row() {
          Circle({ width: 6, height: 6 }).fill('#FF3B30')
          Text(' 离线模式 - 数据不会同步').fontSize(10).fontColor('#FF3B30')
        }.width('100%').height(22).justifyContent(FlexAlign.Center).backgroundColor('#FFF5F5')
      }
      Tabs({ index: this.tab }) {
        TabContent() { FeedPage() }
        TabContent() { SearchPage() }
        TabContent() { CreatePage({ onCreated: () => { this.tab = 0 } }) }
        TabContent() { NotificationsPage() }
        TabContent() { ProfilePage() }
      }
      .barHeight(0).width('100%').layoutWeight(1)
      .onChange((i: number) => { this.tab = i; if (i === 4) AppStorage.setOrCreate('tabRefresh', Date.now()) })

      Row() {
        ForEach(this.tabs, (t: TabItem) => { this.makeTab(t) }, (t: TabItem) => t.idx.toString())
      }
      .width('100%').padding({ left: S_SM, right: S_SM, top: 2, bottom: 4 })
      .backgroundColor(C_CARD).borderWidth({ top: 0.5 }).borderColor(C_BORDER)
    }
    .width('100%').height('100%').backgroundColor(C_BG)
  }
}
