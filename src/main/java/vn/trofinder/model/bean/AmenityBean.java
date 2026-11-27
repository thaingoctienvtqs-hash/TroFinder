package vn.trofinder.model.bean;

public final class AmenityBean {
    private int id;
    private String name;

    public AmenityBean() {
    }

    public AmenityBean(int id, String name) {
        this.id = id;
        this.name = name;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }
}
