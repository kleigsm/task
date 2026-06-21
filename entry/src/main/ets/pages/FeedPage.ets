import { C_PRIMARY, C_BG, C_CARD, C_TEXT1, C_TEXT2, C_TEXT3, C_BORDER, C_GLASS,
  S_XS, S_SM, S_MD, S_LG, S_XL, R_MD, R_LG, R_XL, F_CAPT, F_SM, F_BODY, F_LG,
  CATEGORIES, Category } from '../common/Constants'
import { Post, User } from '../common/Models'
import { MOCK_POSTS, MOCK_USERS } from '../common/MockData'
import router from '@ohos.router'

@Component struct PostCard {
  @ObjectLink post: Post

  build() {
    Column() {
      // Image placeholder
      Column() {
        Text(this.post.user.avatar || this.post.category === 'prompt' ? '💬' :
          this.post.category === 'skill' ? '🛠' : this.post.category === 'vibe' ? '⚡' : this.post.category === 'tutorial' ? '📖' : '🔧')
          .fontSize(36)
      }
      .width('100%').height(120).borderRadius({ topLeft: R_LG, topRight: R_LG })
      .backgroundColor(this.post.category === 'prompt' ? '#E3F2FD' :
        this.post.category === 'skill' ? '#F3E5F5' : this.post.category === 'vibe' ? '#E8F5E9' :
        this.post.category === 'tutorial' ? '#FFF3E0' : '#ECEFF1')
      .justifyContent(FlexAlign.Center)

      Column() {
        Text(this.post.title).fontSize(F_BODY).fontColor(C_TEXT1).fontWeight(FontWeight.Bold)
          .maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis }).width('100%').lineHeight(20)

        Row() {
          Text(this.post.user.displayName).fontSize(F_CAPT).fontColor(C_TEXT3).maxLines(1)
          Blank()
          Row() {
            Image($r('sys.symbol.heart')).width(12).height(12).fillColor(C_TEXT3)
            Text(this.post.likes > 999 ? (this.post.likes/1000).toFixed(1) + 'k' : this.post.likes.toString())
              .fontSize(10).fontColor(C_TEXT3).margin({ left: 2 })
          }
        }.width('100%').margin({ top: S_SM })
      }
      .padding({ left: S_MD, right: S_MD, top: S_MD, bottom: S_MD }).alignItems(HorizontalAlign.Start)
      .width('100%')
    }
    .width('100%').borderRadius(R_LG).backgroundColor(C_CARD)
    .onClick(() => { router.pushUrl({ url: 'pages/PostDetailPage', params: { postId: this.post.id } }) })
  }
}

@Component export struct FeedPage {
  @State posts: Post[] = MOCK_POSTS
  @State activeCat: string = 'all'
  @State leftPosts: Post[] = []
  @State rightPosts: Post[] = []

  aboutToAppear(): void { this.filterPosts('all') }

  filterPosts(catId: string): void {
    this.activeCat = catId
    let filtered = catId === 'all' ? [...MOCK_POSTS] : MOCK_POSTS.filter(p => p.category === catId)
    this.leftPosts = []; this.rightPosts = []
    for (let i = 0; i < filtered.length; i++) {
      if (i % 2 === 0) this.leftPosts.push(filtered[i])
      else this.rightPosts.push(filtered[i])
    }
    this.posts = filtered
  }

  build() {
    Column() {
      // Category tabs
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
        }.scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off)
      }.width('100%').padding({ top: S_SM, bottom: S_SM }).backgroundColor(C_CARD)

      // Waterfall
      Row() {
        List() {
          ForEach(this.leftPosts, (post: Post) => {
            ListItem() { PostCard({ post: post }) }.margin({ bottom: S_SM })
          }, (post: Post) => post.id)
        }.layoutWeight(1).padding({ left: S_MD, right: S_XS })

        List() {
          ForEach(this.rightPosts, (post: Post) => {
            ListItem() { PostCard({ post: post }) }.margin({ bottom: S_SM })
          }, (post: Post) => post.id)
        }.layoutWeight(1).padding({ left: S_XS, right: S_MD })
      }.layoutWeight(1).width('100%').padding({ top: S_SM })
    }
    .width('100%').height('100%').backgroundColor(C_BG)
  }
}
