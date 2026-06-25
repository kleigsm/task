import { C_PRIMARY, C_BG, C_CARD, C_TEXT1, C_TEXT2, C_TEXT3, C_BORDER, C_GLASS,
  S_XS, S_SM, S_MD, S_LG, S_XL, R_MD, R_LG, R_XL, F_CAPT, F_SM, F_BODY,
  CATEGORIES, Category } from '../common/Constants'
import { Post } from '../common/Models'
import { MOCK_POSTS } from '../common/MockData'
import { api } from '../common/ApiClient'
import { UserManager } from '../common/UserManager'
import router from '@ohos.router'

@Component struct PostCard {
  @ObjectLink post: Post

  getCatColor(cat: string): string {
    if (cat === 'prompt') return '#E3F2FD'
    if (cat === 'skill') return '#F3E5F5'
    if (cat === 'vibe') return '#E8F5E9'
    if (cat === 'tutorial') return '#FFF3E0'
    return '#ECEFF1'
  }
  getCatGradient(cat: string): [string, string] {
    if (cat === 'prompt') return ['#667eea', '#764ba2']
    if (cat === 'skill') return ['#f093fb', '#f5576c']
    if (cat === 'vibe') return ['#4facfe', '#00f2fe']
    if (cat === 'tutorial') return ['#fa709a', '#fee140']
    return ['#a8edea', '#fed6e3']
  }

  build() {
    Column() {
      Stack() {
        Column() {
          Text(this.post.category === 'prompt' ? '💬' : this.post.category === 'skill' ? '🛠' :
            this.post.category === 'vibe' ? '⚡' : this.post.category === 'tutorial' ? '📖' : '🔧')
            .fontSize(36)
        }
        .width('100%').height(120).borderRadius({ topLeft: R_LG, topRight: R_LG })
        .linearGradient({ direction: GradientDirection.Top, colors: [
          [this.getCatGradient(this.post.category)[0], 0],
          [this.getCatGradient(this.post.category)[1], 1]
        ]})
        .justifyContent(FlexAlign.Center)

        if (this.post.likes > 5000) {
          Text('🔥 热门').fontSize(9).fontColor('#FFFFFF').fontWeight(FontWeight.Bold)
            .padding({ left: S_SM, right: S_SM, top: 2, bottom: 2 })
            .backgroundColor('#FF4757').borderRadius(8)
            .position({ x: '60%', y: 8 })
        }
      }

      Column() {
        Text(this.post.title).fontSize(F_BODY).fontColor(C_TEXT1).fontWeight(FontWeight.Bold)
          .maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis }).width('100%').lineHeight(20)

        if (this.post.content) {
          Text(this.post.content).fontSize(F_CAPT).fontColor(C_TEXT3)
            .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis }).width('100%').margin({ top: S_XS })
        }

        Row() {
          Row() {
            Circle({ width: 16, height: 16 }).fill('#E3F2FD')
            Text(this.post.user.displayName).fontSize(F_CAPT).fontColor(C_TEXT3).margin({ left: S_XS }).maxLines(1)
            Text(' · ' + this.post.createdAt).fontSize(F_CAPT).fontColor(C_TEXT3)
          }.flexShrink(1)
          Blank()
          Text('❤ ' + (this.post.likes > 999 ? (this.post.likes/1000).toFixed(1) + 'k' : this.post.likes.toString()))
            .fontSize(10).fontColor(this.post.isLiked ? '#FF4757' : C_TEXT3)
          if (this.post.shares > 0) {
            Text('  ↗ ' + this.post.shares).fontSize(10).fontColor(C_TEXT3)
          }
        }.width('100%').margin({ top: S_SM })
      }
      .padding({ left: S_MD, right: S_MD, top: S_MD, bottom: S_MD }).alignItems(HorizontalAlign.Start).width('100%')
    }
    .width('100%').borderRadius(R_LG).backgroundColor(C_CARD)
    .shadow({ radius: 4, color: '#00000008', offsetY: 2 })
    .onClick(() => { router.pushUrl({ url: 'pages/PostDetailPage', params: { postId: this.post.id } }) })
  }
}

@Component export struct FeedPage {
  @State posts: Post[] = []
  @State activeCat: string = 'all'
  @State sortNew: boolean = true
  @State isRefreshing: boolean = false
  @State leftPosts: Post[] = []
  @State rightPosts: Post[] = []
  @State showTopBtn: boolean = false
  private leftScroller: Scroller = new Scroller()
  private rightScroller: Scroller = new Scroller()

  scrollToTop(): void {
    this.leftScroller.scrollToIndex(0); this.rightScroller.scrollToIndex(0)
    this.showTopBtn = false
  }

  aboutToAppear(): void {
    UserManager.getInstance().onFeedPage = this
    api.onMessage((type: string, data: Record<string, Object>) => {
      if (type === 'post:list') {
        let list = data['posts'] as Post[]
        if (list) {
          // Sync bridge posts into MOCK_POSTS so ProfilePage can find them
          for (let bp of list) {
            let existing = MOCK_POSTS.findIndex((p: Post) => p.id === bp.id)
            if (existing > -1) { MOCK_POSTS[existing] = bp }
            else { MOCK_POSTS.unshift(bp) }
          }
          this.posts = list; this.distributePosts(list)
        }
      }
    })
    this.filterPosts('all')
  }

  refreshFeed(): void { this.filterPosts(this.activeCat) }

  filterPosts(catId: string): void {
    this.activeCat = catId
    if (api.isConnected()) {
      api.fetchPosts(catId)
    } else {
      // Offline fallback
      let list = catId === 'all' ? [...MOCK_POSTS] : MOCK_POSTS.filter((p: Post) => p.category === catId)
      this.distributePosts(list)
    }
  }

  distributePosts(list: Post[]): void {
    let filtered = this.sortNew ? [...list] : [...list].sort((a: Post, b: Post) => b.likes - a.likes)
    this.leftPosts = []; this.rightPosts = []
    for (let i = 0; i < filtered.length; i++) {
      if (i % 2 === 0) this.leftPosts.push(filtered[i])
      else this.rightPosts.push(filtered[i])
    }
    this.posts = filtered
  }

  toggleSort(): void { this.sortNew = !this.sortNew; this.distributePosts(this.posts) }

  build() {
    Column() {
      Row() {
        Scroll() {
          Row() {
            ForEach(CATEGORIES, (cat: Category) => {
              Text(cat.icon + ' ' + cat.name).fontSize(F_SM)
                .fontColor(this.activeCat === cat.id ? '#FFFFFF' : C_TEXT2)
                .fontWeight(this.activeCat === cat.id ? FontWeight.Bold : FontWeight.Normal)
                .padding({ left: S_LG, right: S_LG, top: S_SM, bottom: S_SM })
                .borderRadius(20).margin({ right: S_SM })
                .backgroundColor(this.activeCat === cat.id ? C_PRIMARY : C_GLASS)
                .onClick(() => { this.filterPosts(cat.id) })
            }, (cat: Category) => cat.id)
          }.padding({ left: S_LG })
        }.scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off).layoutWeight(1)
        Text(this.sortNew ? '最新' : '最热').fontSize(F_SM).fontColor(C_PRIMARY).fontWeight(FontWeight.Bold)
          .padding({ left: S_MD, right: S_LG, top: S_SM, bottom: S_SM })
          .onClick(() => { this.toggleSort() })
      }.width('100%').padding({ top: S_SM, bottom: S_SM }).backgroundColor(C_CARD)

        Refresh({ refreshing: $$this.isRefreshing }) {
        if (this.leftPosts.length === 0 && this.rightPosts.length === 0) {
          Column() {
            Text('📝').fontSize(48).margin({ bottom: S_MD })
            Text('还没有帖子').fontSize(F_BODY).fontColor(C_TEXT2)
            Text('快来发布第一条吧！').fontSize(F_CAPT).fontColor(C_TEXT3).margin({ top: S_XS })
          }.layoutWeight(1).width('100%').justifyContent(FlexAlign.Center)
        } else {
          Row() {
              List({ scroller: this.leftScroller }) {
              ForEach(this.leftPosts, (post: Post) => {
                ListItem() { PostCard({ post: post }) }.margin({ bottom: S_SM })
              }, (post: Post) => post.id)
            }.layoutWeight(1).padding({ left: S_MD, right: S_XS })
            .onScrollIndex((idx: number) => { this.showTopBtn = idx > 5 })

            List({ scroller: this.rightScroller }) {
              ForEach(this.rightPosts, (post: Post) => {
                ListItem() { PostCard({ post: post }) }.margin({ bottom: S_SM })
              }, (post: Post) => post.id)
            }.layoutWeight(1).padding({ left: S_XS, right: S_MD })

            if (this.showTopBtn) {
              Button() { Text('↑').fontSize(20).fontColor('#FFFFFF') }
              .width(40).height(40).borderRadius(20).backgroundColor(C_PRIMARY)
              .shadow({ radius: 4, color: '#00000020', offsetY: 2 })
              .position({ x: '85%', y: '85%' }).zIndex(2)
              .onClick(() => { this.scrollToTop() })
            }
          }.layoutWeight(1).width('100%').padding({ top: S_SM })
        }
      }
      .onRefreshing(() => {
        this.isRefreshing = true
        this.filterPosts(this.activeCat)
        setTimeout(() => { this.isRefreshing = false }, 1000)
      })
    }
    .width('100%').height('100%').backgroundColor(C_BG)
  }
}
