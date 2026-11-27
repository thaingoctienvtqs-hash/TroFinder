package vn.trofinder.model.bean;

import java.util.List;

public final class PageResult<T> {
    private final List<T> items;
    private final int pageNo;
    private final int pageSize;
    private final long total;

    public PageResult(List<T> items, int pageNo, int pageSize, long total) {
        if (pageNo < 1 || pageSize < 1 || total < 0) {
            throw new IllegalArgumentException("Page number and size must be positive; total must be non-negative.");
        }
        this.items = List.copyOf(items);
        this.pageNo = pageNo;
        this.pageSize = pageSize;
        this.total = total;
    }

    public List<T> getItems() {
        return items;
    }

    public int getPageNo() {
        return pageNo;
    }

    public int getPageSize() {
        return pageSize;
    }

    public long getTotal() {
        return total;
    }
}
