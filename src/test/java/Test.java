import com.ims.entity.Status;
import com.ims.util.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;

public class Test {
    public static void main(String[] args) {
        try(Session session = HibernateUtil.getSessionFactory().openSession()) {

            Status.Type [] values = Status.Type.values();
            Transaction transaction = session.beginTransaction();

            for(Status.Type value : values) {
                Status status = new Status();
                status.setValue(value.name());
                session.persist(status);
            }




            transaction.commit();

        }
    }
}
