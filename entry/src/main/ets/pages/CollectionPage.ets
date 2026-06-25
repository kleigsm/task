import { C_BG, C_CARD, C_TEXT1, C_TEXT2, C_TEXT3, C_PRIMARY, C_RED,
  S_XS, S_SM, S_MD, S_LG, S_XL, F_CAPT, F_SM, F_BODY, F_LG } from '../common/Constants'
import { Post } from '../common/Models'
import { MOCK_POSTS } from '../common/MockData'
import router from '@ohos.router'

@Entry @Component struct CollectionPage {
  @State posts: Post[] = MOCK_POSTS.filter((p: Post) => p.isCollected)

  remove(id: string): void {
    let p = MOCK_POSTS.find((x: Post) => x.id === id)
    if (p) { p.isCollected = false }
    this.posts = MOCK_POSTS.filter((x: Post) => x.isCollected)
  }

  build() {
    Column() {
      Row() {
        Image($r('sys.symbol.chevron_left')).width(24).height(24).fillColor(C_TEXT1).onClick(() => { router.back() })
        Text('我的收藏').fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold).layoutWeight(1).textAlign(TextAlign.Center)
        Text('').width(24)
      }.width('100%').padding({ left: S_LG, right: S_LG, top: S_SM + 2, bottom: S_SM }).backgroundColor(C_CARD)

      if (this.posts.length === 0) {
        Column() {
          Text('⭐').fontSize(48).margin({ bottom: S_MD })
          Text('还没有收藏').fontSize(F_BODY).fontColor(C_TEXT2)
          Text('去发现好内容吧！').fontSize(F_CAPT).fontColor(C_TEXT3).margin({ top: S_XS })
        }.layoutWeight(1).width('100%').justifyContent(FlexAlign.Center)
      } else {
        List() {
          ForEach(this.posts, (p: Post) => {
            ListItem() {
              Row() {
                Text('⭐').fontSize(18).margin({ right: S_MD })
                Text(p.title).fontSize(F_BODY).fontColor(C_TEXT1).fontWeight(FontWeight.Medium).maxLines(1).layoutWeight(1)
                Text(p.user.displayName).fontSize(F_CAPT).fontColor(C_TEXT3).margin({ right: S_MD })
                Button('×').fontSize(F_LG).fontColor(C_TEXT3).backgroundColor(Color.Transparent).width(32).height(32)
                  .onClick(() => { this.remove(p.id) })
              }.width('100%').padding({ left: S_LG, right: S_MD, top: S_MD, bottom: S_MD })
              .onClick(() => { router.pushUrl({ url: 'pages/PostDetailPage', params: { postId: p.id } }) })
            }
          }, (p: Post) => p.id)
        }.layoutWeight(1).width('100%')
      }
    }.width('100%').height('100%').backgroundColor(C_BG)
  }
}
