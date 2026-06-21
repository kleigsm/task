import { C_BG, C_CARD, C_TEXT1, C_TEXT2, C_TEXT3, C_PRIMARY,
  S_XS, S_SM, S_MD, S_LG, R_LG, F_CAPT, F_SM, F_BODY, F_LG } from '../common/Constants'
import { Post } from '../common/Models'
import { MOCK_POSTS } from '../common/MockData'
import router from '@ohos.router'

@Component export struct CollectionPage {
  @State posts: Post[] = MOCK_POSTS.filter(p => p.isCollected)

  build() {
    Column() {
      Row() {
        Image($r('sys.symbol.chevron_left')).width(24).height(24).fillColor(C_TEXT1).onClick(() => { router.back() })
        Text('我的收藏').fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold).layoutWeight(1).textAlign(TextAlign.Center)
        Text('').width(24)
      }.width('100%').padding({ left: S_LG, right: S_LG, top: S_SM + 2, bottom: S_SM }).backgroundColor(C_CARD)

      List() {
        ForEach(this.posts, (p: Post) => {
          ListItem() {
            Row() {
              Column() {
                Text(p.title).fontSize(F_BODY).fontColor(C_TEXT1).fontWeight(FontWeight.Medium).maxLines(1).width('100%')
                Text(p.user.displayName + ' · ' + p.likes + '赞').fontSize(F_CAPT).fontColor(C_TEXT3)
              }.layoutWeight(1).alignItems(HorizontalAlign.Start)
              Text('⭐').fontSize(22)
            }.width('100%').padding({ left: S_LG, right: S_LG, top: S_MD, bottom: S_MD })
            .onClick(() => { router.pushUrl({ url: 'pages/PostDetailPage', params: { postId: p.id } }) })
          }.swipeAction({ end: {
            builder: () => { Row() { Text('取消收藏').fontSize(F_SM).fontColor('#FFFFFF').padding(S_LG) }.height('100%').backgroundColor('#FF4757') },
            onAction: () => {
              p.isCollected = false; this.posts = MOCK_POSTS.filter(x => x.isCollected)
            }
          } })
        }, (p: Post) => p.id)
      }.layoutWeight(1).width('100%')
    }.width('100%').height('100%').backgroundColor(C_BG)
  }
}
