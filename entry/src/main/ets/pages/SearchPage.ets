import { C_BG, C_CARD, C_TEXT1, C_TEXT2, C_TEXT3, C_PRIMARY, C_BORDER,
  S_XS, S_SM, S_MD, S_LG, S_XL, R_MD, R_LG, F_SM, F_BODY,
  HOT_TAGS, VTag, CATEGORIES, Category } from '../common/Constants'
import { Post } from '../common/Models'
import { MOCK_POSTS, MOCK_SEARCH_HISTORY } from '../common/MockData'
import router from '@ohos.router'
import { preferences } from '@kit.ArkData'

@Component export struct SearchPage {
  @State query: string = ''
  @State results: Post[] = []
  @State history: string[] = [...MOCK_SEARCH_HISTORY]
  @State showResults: boolean = false
  private prefs: preferences.Preferences | null = null

  aboutToAppear(): void {
    let params = router.getParams() as Record<string, Object>
    if (params && params['query']) {
      let q = params['query'] as string
      if (q) { this.query = q; this.doSearch(q) }
    }
    let ctx = this.getUIContext().getHostContext()
    if (ctx) {
      preferences.getPreferences(ctx, 'vbdog_search').then(p => {
        this.prefs = p
        p.get('history', '').then((v: preferences.ValueType) => {
          let s = v as string; if (s) { try { this.history = JSON.parse(s) as string[] } catch (e) {} }
        })
      })
    }
  }

  doSearch(q: string): void {
    if (!q.trim()) return
    this.query = q; this.showResults = true
    this.results = MOCK_POSTS.filter(p =>
      p.title.includes(q) || p.content.includes(q) || p.tags.some(t => t.includes(q))
    )
    if (!this.history.includes(q)) { this.history = [q, ...this.history].slice(0, 10); this.saveHistory() }
  }

  clearHistory(): void { this.history = []; this.saveHistory() }
  saveHistory(): void { if (this.prefs) this.prefs.put('history', JSON.stringify(this.history)) }

  build() {
    Column() {
      // Search bar
      Row() {
        Row() {
          Text('🔍').fontSize(16).margin({ right: S_SM })
          TextInput({ placeholder: '搜索prompt、skill、标签...', text: this.query })
            .placeholderColor(C_TEXT3).fontColor(C_TEXT1).fontSize(F_BODY)
            .backgroundColor(Color.Transparent).layoutWeight(1).height(40)
            .onChange((v: string) => { this.query = v }).onSubmit(() => { this.doSearch(this.query) })
        }
        .layoutWeight(1).backgroundColor(C_CARD).borderRadius(22).borderWidth(1).borderColor(C_BORDER).padding({ left: S_LG }).height(42)

        if (this.showResults) {
          Text('取消').fontSize(F_SM).fontColor(C_PRIMARY).margin({ left: S_MD })
            .onClick(() => { this.showResults = false; this.query = '' })
        }
      }.width('100%').padding({ left: S_LG, right: S_LG, top: S_SM, bottom: S_SM }).backgroundColor(C_CARD)

      if (this.showResults) {
        // Results
        List() {
          ForEach(this.results, (post: Post) => {
            ListItem() {
              Row() {
                Column() {
                  Text(post.title).fontSize(F_BODY).fontColor(C_TEXT1).fontWeight(FontWeight.Medium).maxLines(1).width('100%')
                  Row() {
                    Text(post.user.displayName).fontSize(F_SM).fontColor(C_TEXT3)
                    Text(' · ' + post.likes + '赞').fontSize(F_SM).fontColor(C_TEXT3)
                  }.margin({ top: 2 })
                }.layoutWeight(1).alignItems(HorizontalAlign.Start)
                Text(post.category === 'prompt' ? '💬' : post.category === 'skill' ? '🛠' : post.category === 'vibe' ? '⚡' : '📖').fontSize(20)
              }.width('100%').padding({ left: S_LG, right: S_LG, top: S_MD, bottom: S_MD })
              .onClick(() => { router.pushUrl({ url: 'pages/PostDetailPage', params: { postId: post.id } }) })
            }
          }, (post: Post) => post.id)
          if (this.results.length === 0) {
            ListItem() { Text('没有找到相关内容').fontSize(F_BODY).fontColor(C_TEXT3).width('100%').textAlign(TextAlign.Center).padding(40) }
          }
        }.layoutWeight(1).width('100%')
      } else {
        // History + hot tags + categories
        Column() {
          if (this.history.length > 0) {
            Row() {
              Text('搜索历史').fontSize(F_BODY).fontColor(C_TEXT1).fontWeight(FontWeight.Bold).layoutWeight(1)
              Text('清除').fontSize(F_SM).fontColor(C_TEXT3).onClick(() => { this.clearHistory() })
            }.width('100%').padding({ left: S_LG, right: S_LG, top: S_LG })
            Row() {
              ForEach(this.history.slice(0, 6), (h: string) => {
                Text(h).fontSize(F_SM).fontColor(C_TEXT2).padding({ left: S_MD, right: S_MD, top: S_SM, bottom: S_SM })
                  .backgroundColor(C_CARD).borderRadius(16).margin({ right: S_SM, bottom: S_SM })
                  .onClick(() => { this.query = h; this.doSearch(h) })
              }, (h: string) => h)
            }.width('100%').padding({ left: S_LG, right: S_LG, top: S_SM })
          }

          Text('热门标签').fontSize(F_BODY).fontColor(C_TEXT1).fontWeight(FontWeight.Bold)
            .width('100%').padding({ left: S_LG, top: S_LG })
          Row() {
            ForEach(HOT_TAGS, (t: VTag) => {
              Text((t.hot ? '🔥 ' : '') + t.name).fontSize(F_SM).fontColor(C_TEXT2)
                .padding({ left: S_MD, right: S_MD, top: S_SM, bottom: S_SM })
                .backgroundColor(C_CARD).borderRadius(16).margin({ right: S_SM, bottom: S_SM })
                .onClick(() => { this.doSearch(t.name) })
            }, (t: VTag) => t.id)
          }.width('100%').padding({ left: S_LG, right: S_LG, top: S_SM })
        }.width('100%')
      }
    }.width('100%').height('100%').backgroundColor(C_BG)
  }
}
