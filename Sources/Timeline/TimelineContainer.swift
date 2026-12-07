import UIKit

public final class TimelineContainer: UIScrollView {
    private enum PendingScroll {
        case firstEvent(animated: Bool)
        case hour24(Float, animated: Bool)
    }

    public let timeline: TimelineView
    private var pendingScroll: PendingScroll?

    private var hasValidLayoutForScrolling: Bool {
        bounds.size.height > 0 && contentSize.height > 0
    }
    
    public init(_ timeline: TimelineView) {
        self.timeline = timeline
        super.init(frame: .zero)
    }
    
    @available(*, unavailable)
    required public init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override public func layoutSubviews() {
        super.layoutSubviews()
        timeline.frame = CGRect(x: 0, y: 0, width: bounds.width, height: timeline.fullHeight)
        if contentSize != timeline.frame.size {
            contentSize = timeline.frame.size
        }
        timeline.offsetAllDayView(by: contentOffset.y)
        
        
        //adjust the scroll insets
        let allDayViewHeight = timeline.allDayViewHeight
        let bottomSafeInset = Double(window?.safeAreaInsets.bottom ?? 0.0)
        scrollIndicatorInsets = UIEdgeInsets(top: allDayViewHeight, left: 0, bottom: bottomSafeInset, right: 0)
        contentInset = UIEdgeInsets(top: allDayViewHeight, left: 0, bottom: bottomSafeInset, right: 0)
        
        if let pendingScroll, hasValidLayoutForScrolling {
            self.pendingScroll = nil
            switch pendingScroll {
            case .firstEvent(let animated):
                scrollToFirstEvent(animated: animated)
                if !animated {
                    timeline.offsetAllDayView(by: contentOffset.y)
                }
            case .hour24(let hour24, let animated):
                scrollTo(hour24: hour24, animated: animated)
                if !animated {
                    timeline.offsetAllDayView(by: contentOffset.y)
                }
            }
        }
    }
    
    public func prepareForReuse() {
        pendingScroll = nil
        timeline.prepareForReuse()
    }
    
    public func scrollToFirstEvent(animated: Bool) {
        guard hasValidLayoutForScrolling else {
            pendingScroll = .firstEvent(animated: animated)
            setNeedsLayout()
            return
        }
        pendingScroll = nil
        let allDayViewHeight = timeline.allDayViewHeight
        let padding = allDayViewHeight + 8
        if let yToScroll = timeline.firstEventYPosition {
            setTimelineOffset(CGPoint(x: contentOffset.x, y: yToScroll - padding), animated: animated)
        }
    }
    
    public func scrollTo(hour24: Float, animated: Bool = true) {
        guard hasValidLayoutForScrolling else {
            pendingScroll = .hour24(hour24, animated: animated)
            setNeedsLayout()
            return
        }
        pendingScroll = nil
        let percentToScroll = Double(hour24 / 24)
        let yToScroll = contentSize.height * percentToScroll
        let padding: Double = 8
        setTimelineOffset(CGPoint(x: contentOffset.x, y: yToScroll - padding), animated: animated)
    }
    
    private func setTimelineOffset(_ offset: CGPoint, animated: Bool) {
        let yToScroll = offset.y
        let topOfScrollView = -adjustedContentInset.top
        let bottomOfScrollView = max(topOfScrollView, contentSize.height + adjustedContentInset.bottom - bounds.size.height)
        let newContentY = min(max(yToScroll, topOfScrollView), bottomOfScrollView)
        setContentOffset(CGPoint(x: offset.x, y: newContentY), animated: animated)
    }
}
